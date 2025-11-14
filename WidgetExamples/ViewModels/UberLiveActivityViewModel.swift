//
//  LiveActivityManager.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import Foundation
import ActivityKit
import SharedModels
import Observation

@MainActor
@Observable
class UberLiveActivityViewModel {
    /// The currently active Ride live activity.
    var currentActivity: Activity<RideActivityAttributes>?
    
    /// Indicates whether an activity is currently running.
    var isActivityRunning: Bool = false
    
    /// Indicates whether Live Activities are enabled on the device.
    var isWidgetActivityEnabled: Bool = false
    
    
    /// Checks for already running Live Activities and restores them if available.
    ///
    /// This method is useful when the app launches or becomes active and a Live Activity
    /// was started earlier (e.g., before termination or background).
    ///
    /// It assigns the existing activity to `currentActivity`
    /// and updates the related state flags.
    func checkForExistingActivities() {
        let activities = Activity<RideActivityAttributes>.activities
        if let existingActivity = activities.first {
            currentActivity = existingActivity
            isActivityRunning = true
            isWidgetActivityEnabled = true
        }
    }
    
    
    /// Starts a new Live Activity for the ride.
    ///
    /// - Checks whether Live Activities are enabled on the device.
    /// - Creates a new `RideActivityAttributes` instance.
    /// - Sets the initial content state (progress 0%, “Starting Ride…”).
    /// - Requests the Live Activity from the system.
    /// - Stores the resulting activity and marks it as running.
    /// - Automatically begins simulating progress updates.
    ///
    /// Use this to begin a ride workflow.
    func startActivity() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live activites are not enabled")
            return
        }
        
        let attributes = RideActivityAttributes(activityId: UUID().uuidString)
        let initialState = RideActivityAttributes.ContentState(progress: 0.0, title: "Starting Ride...")
        
        do {
            let activity = try Activity<RideActivityAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: nil),
                pushType: nil
            )
            currentActivity = activity
            isActivityRunning = true
            print("Live Activity started: \(activity.id)")
            
            await simulateProgress()
        } catch {
            print("Error starting Live Activity: \(error)")
        }
    }
    
    /// Ends the currently running Live Activity.
    ///
    /// - Sets the final content state to 100% with the title “Ride Completed”.
    /// - Notifies ActivityKit that the activity should end.
    /// - Resets internal state flags and clears the activity reference.
    ///
    /// Use this to complete the ride flow.
    func stopActivity() async {
        guard let currentActivity else { return }
        let finalState = RideActivityAttributes.ContentState(progress: 1.0, title: "Ride Completed")
        
        await currentActivity.end(.init(state: finalState, staleDate: nil))
        
        self.currentActivity = nil
        self.isActivityRunning = false
        
        print("Live activity stopped")
    }
    
    
    /// Simulates ride progress updates to the Live Activity.
    ///
    /// - Updates progress from 0% to 100% in 2% increments.
    /// - After each update, waits 2 seconds.
    /// - If the activity is stopped mid-way, the loop exits early.
    /// - Once progress reaches 100%, the activity is automatically ended.
    ///
    /// This is demo logic for development.
    /// In a real app, you would replace this with real ride status updates.
    private func simulateProgress() async {
        guard isActivityRunning else { return }
        
        for progress in stride(from: 0.0, to: 1.0, by: 0.02) {
            guard isActivityRunning, let activity = currentActivity else { break }
            
            let updatedState = RideActivityAttributes.ContentState(
                progress: progress,
                title: "Ride in Progress... \(Int(progress * 100))%"
            )
            
            await activity.update(.init(state: updatedState, staleDate: nil))
            
            try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        }
        await stopActivity()
    }
}
