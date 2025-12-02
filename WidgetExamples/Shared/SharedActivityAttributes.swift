//
//  SharedAttributes.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 11. 22..
//

import ActivityKit
import SwiftUI

//MARK: - Uber Ride Activity Attributes
public struct RideActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var progress: Double
        public var title: String
        
        public init(progress: Double, title: String) {
            self.progress = progress
            self.title = title
        }
    }
    
    public var activityId: String
    public init(activityId: String) {
        self.activityId = activityId
    }
}

//MARK: - Score Activity Attributes
public struct ScoreActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var homeTitle: String
        public var awayTitle: String
        public var homeTeamScore: Int
        public var awayTeamScore: Int
        public var homeSymbol: String?
        public var awaySymbol: String?
        public var isGamingOver: Bool
        
        public init(homeTitle: String, awayTitle: String, homeTeamScore: Int, awayTeamScore: Int, homeSymbol: String?, awaySymbol: String?, isGamingOver: Bool) {
            self.homeTitle = homeTitle
            self.awayTitle = awayTitle
            self.homeTeamScore = homeTeamScore
            self.awayTeamScore = awayTeamScore
            self.homeSymbol = homeSymbol
            self.awaySymbol = awaySymbol
            self.isGamingOver = isGamingOver
        }
    }
    
    public var activityId: String
    public init(activityId: String) {
        self.activityId = activityId
    }
}
