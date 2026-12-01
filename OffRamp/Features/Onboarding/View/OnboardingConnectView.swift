//
//  OnboardingConnectView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingConnectView: View {
    @State var isZeroSetup: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 12)  {
                Text("LIVE COUNTER TRIGGER")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.accentPrimary)
                
                Text("Connect live counter.")
                    .font(.largeTitle.bold())
            }
            
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading) {
                        Text("AUTOMATIC ON APP OPEN · RECOMMENDED")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.accentPrimary)
                        
                        VStack(alignment: .leading) {
                            Text(
                                "1. Shortcuts -> Automation -> App\n2. Select TikTok & Instagram -> Is Opened\n3. Run 'ScrollPulse Check-In' (Ask Before: Off)"
                            )
                            .font(.footnote)
                            .lineHeight(.exact(points: 22))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(.surfaceSubtitle, in: RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            
                        } label: {
                            Text("Open Shortcuts")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.inkPrimary, in: RoundedRectangle(cornerRadius: 12))
                        
                        Button {
                            
                        } label: {
                            HStack {
                                Image(systemName: "checkmark")
                                
                                Text("Mark Ready")
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(.accentSage)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentSage.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                AppCard {
                    VStack(alignment: .leading) {
                        Text("ZERO-SETUP EVENING COUNTER")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.accentSage)
                        
                        Toggle(
                            isOn: $isZeroSetup
                        ) {
                            Text("Auto-start Lock Screen pacing timer at 22:30 without Shortcuts.")
                                .font(.subheadline)
                                .foregroundStyle(.inkSecondary)
                        }
                        .padding(.top, 4)
                        
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    OnboardingConnectView()
}
