//
//  ScoreLiveActivityManager.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import Foundation
import Observation
@preconcurrency import ActivityKit
import SharedModels

@MainActor
@Observable
class LiveScoreActivityViewModel {
    /// The currently active Live Activity (if any).
    var currentActivity: Activity<ScoreActivityAttributes>?
    
    /// Indicates whether an activity is currently running.
    var isActivityRunning: Bool = false
    
    /// Indicates whether widget activities are enabled on this device.
    var isWidgetActivityEnabled: Bool = false
    
    
    /// Timers to simulating score updates for the home team and away team
    private var homeTimer: Timer?
    private var awayTimer: Timer?
    
    //MARK: - Mock data (Team info)
    private let homeTitle = "Athletic"
    private let awayTitle = "Legion"
    
    private let homeSymbol = "https://media.api-sports.io/football/teams/3995.png"
    private let awaySymbol = "https://media.api-sports.io/football/teams/3989.png"
    
    private var homeScore = 0
    private var awayScore = 0
    
    /// File paths for cached team logos.
    var homeSymbolFileName: String?
    var awaySymbolFileName: String?
    
    /// Initialization
    /// Downloads and stores team logos locally so the widget can load them instanly.
    init() {
        Task {
            if let data = await downloadImageData(from: homeSymbol) {
                homeSymbolFileName = SharedImageManager.saveImage(data, fileName: "home_3995.png")
            }
            if let data = await downloadImageData(from: awaySymbol) {
                awaySymbolFileName = SharedImageManager.saveImage(data, fileName: "away_3989.png")
            }
        }
    }
    
    /// Downloads raw image data from a remote URL.
    /// - Parameter urlString: URL string pointing to a PNG or JPEG resource.
    /// - Returns: The downloaded image data, or `nil` if the request fails.
    private func downloadImageData(from urlString: String) async -> Data? {
        guard let url = URL(string: urlString) else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return data
        } catch {
            print("Image download failed: \(error)")
            return nil
        }
    }
    
    
    /// Restores a previously running Live Activity (if one exists).
    /// Should be called at app launch or when returning to the foreground.
    func checkForExistingActivities() {
        let activities = Activity<ScoreActivityAttributes>.activities
        if let existingActivity = activities.first {
            currentActivity = existingActivity
            isActivityRunning = true
            isWidgetActivityEnabled = true
        }
    }
    
    
    /// Constructs a content state for the scoreboard.
    /// - Parameters:
    ///   - homeScore: The current score of the home team.
    ///   - awayScore: The current score of the away team.
    ///   - isGamingOver: Whether the match is finished.
    /// - Returns: A fully configured `ContentState`.
    func updateContentState(homeScore: Int, awayScore: Int, isGamingOver: Bool) -> ScoreActivityAttributes.ContentState {
        let state = ScoreActivityAttributes.ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: homeScore,
            awayTeamScore: awayScore,
            homeSymbol: homeSymbolFileName,
            awaySymbol: awaySymbolFileName,
            isGamingOver: isGamingOver
        )
        return state
    }
    
    
    /// Starts a new Live Activity and begins simulating the match.
    /// This will:
    /// - Request a new Live Activity session
    /// - Initialize scores to zero
    /// - Start timers to simulate scoring events
    func startActivity() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live activites are not enabled")
            return
        }
        
        let attributes = ScoreActivityAttributes(activityId: UUID().uuidString)
        let state = updateContentState(homeScore: 0, awayScore: 0, isGamingOver: false)
        
        do {
            let activity = try Activity<ScoreActivityAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
            currentActivity = activity
            isActivityRunning = true
            print("Live Activity started: \(activity.id)")
            
            simulateProgress()
        } catch {
            print("Error starting Live Activity: \(error)")
        }
    }
    
    
    /// Ends the Live Activity and stops all timers.
    /// Called either manually, or automatically when a team reaches 7 points.
    func stopActivity() async {
        guard let currentActivity else { return }
        
        let finalState = updateContentState(homeScore: homeScore, awayScore: awayScore, isGamingOver: true)
        await currentActivity.end(.init(state: finalState, staleDate: nil))
        
        self.currentActivity = nil
        self.isActivityRunning = false
        self.homeTimer = nil
        self.awayTimer = nil
        
        print("Live activity stopped")
    }
    
    
    /// Starts the fake score update loop.
    /// Two timers simulate the two teams scoring at different intervals.
    private func simulateProgress() {
        startScoreTimer(interval: 3.0, team: "home")
        startScoreTimer(interval: 5.0, team: "away")
    }
    
    
    /// Creates a repeating timer for one of the teams.
    /// Each tick increases that team's score and updates the Live Activity.
    ///
    /// - Parameters:
    ///   - interval: How often this team scores a point.
    ///   - team: `"home"` or `"away"`
    private func startScoreTimer(interval: TimeInterval, team: String) {
        guard let currentActivity else { return }
        
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            Task { @MainActor in
                // Increase team score
                if team == "home" {
                    self.homeScore += 1
                } else {
                    self.awayScore += 1
                }
                
                //End the match if a team reaches 7
                if self.homeScore >= 7 || self.awayScore >= 7 {
                    self.homeTimer?.invalidate()
                    self.awayTimer?.invalidate()
                    await self.stopActivity()
                    return
                }
                
                //Apple update
                let updatedState = self.updateContentState(homeScore: self.homeScore, awayScore: self.awayScore, isGamingOver: false)
                await currentActivity.update(.init(state: updatedState, staleDate: nil))
            }
        }
        // Store the timer reference
        if team == "home" {
            homeTimer = timer
        } else {
            awayTimer = timer
        }
    }
}
