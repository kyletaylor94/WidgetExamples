//
//  UberActivityLiveActivity.swift
//  UberActivity
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import ActivityKit
import WidgetKit
import SwiftUI
import SharedModels

struct RideLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RideActivityAttributes.self) { context in
            // Lock Screen Live Activity View
            LockScreenLiveActivityView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    dynamicIslandContent(
                        alignment: .center,
                        textOne: "Driver",
                        textTwo: "John D.",
                        padding: .leading,
                        paddingValue: 0
                    )
                }
                
                DynamicIslandExpandedRegion(.center) {
                    VStack{
                        Image(.uberCar)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 60)
                    }
                    .padding(.leading, 30)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    dynamicIslandContent(
                        alignment: .trailing,
                        textOne: "ETA",
                        textTwo: "2 min",
                        padding: .trailing,
                        paddingValue: 10
                    )
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.gray.opacity(0.3))
                                .frame(height: 8)
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.white)
                                .frame(width: max(0, context.state.progress * geometry.size.width), height: 8)
                            
                            Image(.carOne)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                                .offset(x: max(0, (context.state.progress * geometry.size.width - 10)), y: -8)
                        }
                    }
                    .frame(height: 24)
                    .padding(.top, 8)
                }
            } compactLeading: {
                // Compact Leading (Driver Icon)
                Image(.carOne)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
            } compactTrailing: {
                // Compact Trailing (ETA - Estimated Travel Time)
                Text("2m")
                    .font(.caption)
                    .fontWeight(.semibold)
            } minimal: {
                // Minimal (Just Icon)
                Image(.carOne)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
            }
        }
    }
    private func dynamicIslandContent(
        alignment: HorizontalAlignment,
        textOne: String,
        textTwo: String,
        padding: Edge.Set,
        paddingValue: CGFloat?
    ) -> some View {
        VStack(alignment: alignment) {
            Text(textOne)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(textTwo)
                .font(.headline)
                .fontWeight(.semibold)
        }
        .padding(padding, paddingValue!)
    }
}


struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<RideActivityAttributes>
    
    var body: some View {
        VStack(spacing: 16) {
            Text(context.state.title)
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 5) {
                    topContent()
                    progressView()
                }
                
                // Progress bar with moving square
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background track
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.gray.opacity(0.3))
                            .frame(height: 8)
                        
                        // Progress fill
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.white)
                            .frame(width: max(0, context.state.progress * geometry.size.width), height: 8)
                        
                        // Moving car indicator
                        Image(.carOne)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                            .offset(x: max(0, (context.state.progress * geometry.size.width - 10)),y: -7)
                    }
                }
                .frame(height: 80)
            }
        }
        .padding()
        .background(.ultraThickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func topContent() -> some View {
        HStack{
            VStack(alignment: .leading) {
                Text("Pickup in 2 min")
                
                    .fontWeight(.semibold)
                Text("3xFH2C | Tesla Model 3")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
            
            Spacer()
            
            Image(.uberCar)
                .resizable()
                .scaledToFill()
                .frame(height: 90, alignment: .trailing)
                
        }
        .frame(height: 90)
    }
    
    private func progressView() -> some View {
        HStack {
            Text("Progress")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            // Progress percentage
            Text("\(Int(context.state.progress * 100))%")
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

#Preview("Live Activity", as: .content, using: RideActivityAttributes(activityId: "preview")) {
    RideLiveActivity()
} contentStates: {
    RideActivityAttributes.ContentState(progress: 0.3, title: "Uber")
    RideActivityAttributes.ContentState(progress: 0.6, title: "Test Activity")
    RideActivityAttributes.ContentState(progress: 1.0, title: "Test Activity")
}


#Preview("Dynamic Island", as: .dynamicIsland(.expanded), using: RideActivityAttributes(activityId: "preview")) {
    RideLiveActivity()
    } contentStates: {
    RideActivityAttributes.ContentState(progress: 0.3, title: "Uber Expanded")
}

#Preview("Dynamic Island", as: .dynamicIsland(.compact), using: RideActivityAttributes(activityId: "preview")) {
    RideLiveActivity()
    } contentStates: {
    RideActivityAttributes.ContentState(progress: 0.6, title: "Uber Compac")
}

#Preview("Dynamic Island", as: .dynamicIsland(.minimal), using: RideActivityAttributes(activityId: "preview")) {
    RideLiveActivity()
    } contentStates: {
    RideActivityAttributes.ContentState(progress: 0.3, title: "Uber Minimum")
}
