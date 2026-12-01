//
//  OnboardingConstant.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

struct PeripheralAwareness {
    var title: String
    var description: String
}

class OnboardingConstant {
    let peripherals: [PeripheralAwareness] = [
        PeripheralAwareness(title: "Live Session Counter", description: "Visible in Dynamic Island & Safari without covering video or blocking DMs."),
        PeripheralAwareness(title: "Built-In On-Device AI", description: "Silently analyzes scroll time & app usage offline—zero downloads, zero accounts."),
    ]
}
