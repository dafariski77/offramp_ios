//
//  ReasonCardOption.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct ReasonCardOption: View {
    var isSelected: Bool
    
    var body: some View {
        AppCard(backgroundColor: isSelected ? .accentPrimary : .surfaceCard) {
            HStack(alignment: .top, spacing: 18) {
                Image(systemName: "moon.zzz")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28)
                    .foregroundStyle(isSelected ? .inkPrimary : .black)
                
                VStack(alignment: .leading) {
                    Text("Boredom or restlessness")
                        .fontWeight(.semibold)
                        .foregroundStyle(isSelected ? .inkPrimary : .black)
                    
                    Text("Nothing else feels interesting enough")
                        .fontWeight(.medium)
                        .foregroundStyle(.inkSecondary)
                }
            }
            .padding(.bottom, 14)
        }
    }
}

#Preview {
    ReasonCardOption(isSelected: true)
}
