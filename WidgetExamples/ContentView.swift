//
//  ContentView.swift
//  WidgetExamples
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import SwiftUI
import ActivityKit
import SharedModels

struct ContentView: View {
    @State private var uberLiveActivityManager = UberLiveActivityViewModel()
    @State private var scoreActiviyManager = LiveScoreActivityViewModel()
    var body: some View {
        NavigationStack{
            VStack(spacing: 20) {
                VStack(spacing: 16) {
                    
                    //MARK: - Toggles
                    Toggle("Live Activity Status - Uber example", isOn: $uberLiveActivityManager.isWidgetActivityEnabled)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    Toggle("Live Activity Status - Score example", isOn: $scoreActiviyManager.isWidgetActivityEnabled)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    
                    //MARK: - Show activity IDs
                    if let uberActivity = uberLiveActivityManager.currentActivity {
                        showActivityIDView(activity: uberActivity.id)
                    }
                    
                    if let scoreActivity = scoreActiviyManager.currentActivity {
                        showActivityIDView(activity: scoreActivity.id)
                    }
                }
                
                Spacer()
                //MARK: - Info Section
                createInfoSection()
            }
            .navigationTitle("Live Activity Demo")
            .padding()
            .onChange(of: uberLiveActivityManager.isWidgetActivityEnabled) { _, newValue in
                ///If toggle is turned off, stop the activity else start it
                if !newValue && uberLiveActivityManager.isActivityRunning {
                    Task { await uberLiveActivityManager.stopActivity() }
                } else {
                    Task { await uberLiveActivityManager.startActivity() }
                }
            }
            .onChange(of: scoreActiviyManager.isWidgetActivityEnabled, { oldValue, newValue in
                if !newValue && scoreActiviyManager.isActivityRunning {
                    Task { await scoreActiviyManager.stopActivity() }
                } else {
                    Task { await scoreActiviyManager.startActivity() }
                }
            })
            .onAppear {
                uberLiveActivityManager.checkForExistingActivities()
                uberLiveActivityManager.checkForExistingActivities()
            }
        }
    }
    
    private func createInfoSection() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("How it works:")
                .font(.headline)
            Text("1. Enable the toggle")
            Text("2. Check your Lock Screen & Dynamic Island")
            Text("3. Progress will update")
        }
        .font(.caption)
        .foregroundColor(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    @ViewBuilder
    private func showActivityIDView(activity: String?) -> some View {
        if let activity  {
            RoundedRectangle(cornerRadius: 12)
                .foregroundStyle(.ultraThinMaterial)
                .overlay {
                    VStack(spacing: 10) {
                        Text("Activity ID:")
                            .foregroundStyle(.primary)
                        Text("\(activity)")
                            .foregroundColor(.secondary)
                    }
                    .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 150)
        }
    }
}


#Preview {
    NavigationStack{
        ContentView()
    }
}
