//
//  SevenDayHistoryView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI

struct SevenDayHistoryView: View {
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack(alignment: .leading) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                            
                            HStack {
                                AppBadge(
                                    text: "Unwinding",
                                    style: .custom(
                                        foreground: .accentPrimary,
                                        border: .accentPrimary
                                    ),
                                    size: .large
                                )
                                
                                AppBadge(
                                    text: "Avoiding Task",
                                    style: .custom(
                                        foreground: .inkSecondary,
                                        background: .canvasPrimary,
                                        border: .hairlineBorder,
                                    ),
                                    size: .large
                                )
                                
                                AppBadge(
                                    text: "Bored",
                                    style: .custom(
                                        foreground: .inkSecondary,
                                        background: .canvasPrimary,
                                        border: .hairlineBorder,
                                    ),
                                    size: .large
                                )
                            }
                            .padding(.vertical, 10)
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("EVENING WIND-DOWN")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)
                    
                    AppCard {
                        VStack {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    Text("TikTok")
                                        .font(.title3.weight(.medium))
                                    
                                    Text("22:40 - 22:54")
                                        .font(.headline.weight(.regular))
                                        .foregroundStyle(.inkSecondary)
                                }
                                
                                Spacer()
                                
                                Text("14m")
                                    .padding(.horizontal)
                                    .padding(.vertical, 7)
                                    .background(.surfaceSubtitle, in: Capsule())
                                    .fontWeight(.medium)
                                    .foregroundStyle(.inkPrimary)
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    SevenDayHistoryView()
}
