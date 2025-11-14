//
//  ScoreActivity.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import Foundation
import WidgetKit
import SwiftUI
import SharedModels

struct ScoreActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ScoreActivityAttributes.self) { context in
            /// Lock Screen Live Activity View
            LockScreenLiveActivityScoreView(context: context)
        } dynamicIsland: { context in
            dynamicIsland()
        }
    }
    
    private func dynamicIsland() -> DynamicIsland {
        DynamicIsland {
            DynamicIslandExpandedRegion(.leading) { EmptyView() }
            DynamicIslandExpandedRegion(.center) { EmptyView() }
            DynamicIslandExpandedRegion(.trailing) { EmptyView() }
            DynamicIslandExpandedRegion(.bottom) { EmptyView() }
        } compactLeading: {
            EmptyView()
        } compactTrailing: {
            EmptyView()
        } minimal: {
            EmptyView()
        }
    }
}

struct LockScreenLiveActivityScoreView: View {
    let context: ActivityViewContext<ScoreActivityAttributes>
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                teamView(
                    fileName: context.state.homeSymbol ?? "",
                    teamName: context.state.homeTitle,
                    teamSymbol: .home
                )
                
                VStack(spacing: 12) {
                    scoreView(
                        homeScore: context.state.homeTeamScore,
                        awayScore: context.state.awayTeamScore
                    )
                    
                    if context.state.isGamingOver {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(.green,style: StrokeStyle())
                            .frame(width: 110, height: 20)
                            .overlay {
                                Text("Match Ended")
                                    .font(.subheadline)
                            }
                            .padding(.bottom)
                    }
                }
                .padding(.top)
                
                teamView(
                    fileName: context.state.awaySymbol ?? "",
                    teamName: context.state.awayTitle,
                    teamSymbol: .away
                )
            }
        }
    }
    private func teamView(fileName: String?, teamName: String, teamSymbol: ImageResource) -> some View {
        VStack(spacing: 0) {
            if let image = SharedImageManager.loadImage(fileName: fileName ?? "") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 70)
            } else {
                Image(teamSymbol)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 70)
            }
            
            Text(teamName)
                .fontWeight(.semibold)
                .font(.caption)
        }
    }
    
    private func scoreView(homeScore: Int, awayScore: Int) -> some View {
        HStack(spacing: 25) {
            //scores
            Text("\(homeScore)")
            
            Text(":")
                .foregroundStyle(.secondary)
            
            Text("\(awayScore)")
        }
        .font(.largeTitle)
        .fontWeight(.heavy)
    }
}

#Preview("Live Activity", as: .content, using: ScoreActivityAttributes(activityId: "preview")) {
    ScoreActivity()
} contentStates: {
    let homeTitle = "Athletic"
    let awayTitle = "Legion"
    let homeSymbol = "homeImage.png"
    let awaySymbol = "awayImage.png"
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 0,
            awayTeamScore: 0,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: false
        )
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 1,
            awayTeamScore: 1,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: false
        )
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 3,
            awayTeamScore: 1,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: true
        )
}


#Preview("Dynamic Island", as: .dynamicIsland(.expanded), using: ScoreActivityAttributes(activityId: "preview")) {
    ScoreActivity()
} contentStates: {
    let homeTitle = "Athletic"
    let awayTitle = "Legion"
    let homeSymbol = "homeImage.png"
    let awaySymbol = "awayImage.png"
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 0,
            awayTeamScore: 0,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: false
        )
}

#Preview("Dynamic Island", as: .dynamicIsland(.compact), using: ScoreActivityAttributes(activityId: "preview")) {
    ScoreActivity()
} contentStates: {
    let homeTitle = "Athletic"
    let awayTitle = "Legion"
    let homeSymbol = "homeImage.png"
    let awaySymbol = "awayImage.png"
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 1,
            awayTeamScore: 1,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: false
        )
}

#Preview("Dynamic Island", as: .dynamicIsland(.minimal), using: ScoreActivityAttributes(activityId: "preview")) {
    ScoreActivity()
} contentStates: {
    let homeTitle = "Athletic"
    let awayTitle = "Legion"
    let homeSymbol = "homeImage.png"
    let awaySymbol = "awayImage.png"
    
    ScoreActivityAttributes
        .ContentState(
            homeTitle: homeTitle,
            awayTitle: awayTitle,
            homeTeamScore: 3,
            awayTeamScore: 1,
            homeSymbol: homeSymbol,
            awaySymbol: awaySymbol,
            isGamingOver: true
        )
}
