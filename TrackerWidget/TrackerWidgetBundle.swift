//
//  TrackerWidgetBundle.swift
//  TrackerWidget
//
//  Created by Dafa Riski on 04/12/26.
//

import WidgetKit
import SwiftUI

@main
struct TrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        PaceWidget()
        TrackerActivityWidget()
    }
}
