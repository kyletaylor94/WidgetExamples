//
//  UberActivityBundle.swift
//  UberActivity
//
//  Created by Turdesan Csaba on 2025. 09. 28..
//

import WidgetKit
import SwiftUI

@main
struct UberActivityBundle: WidgetBundle {
    var body: some Widget {
        RideLiveActivity()
        ScoreActivity()
    }
}
