//
//  OnboardingPeripheralView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingPeripheralView: View {
    private let peripherals = OnboardingConstant().peripherals
    
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 12)  {
                Text("PERIPHERAL AWARENESS")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.accentPrimary)
                
                Text("See time pass\nwhile you scroll.")
                    .font(.largeTitle.bold())
                
                Text("A quiet peripheral timer runs while you watch short-form feeds, while built-in on-device AI surfaces one clear daily pattern.")
                    .font(.body)
                    .foregroundStyle(.inkSecondary)
            }
            
            VStack(spacing: 16) {
                ForEach(peripherals, id: \.title) { peripheral in
                    AppCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(peripheral.title)
                                .font(.headline.weight(.semibold))
                            
                            Text(peripheral.description)
                                .font(.subheadline)
                                .foregroundStyle(.inkSecondary)
                        }
                        .padding(6)
                    }
                }
                
            }
            .padding(.top, 30)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    OnboardingPeripheralView()
}
