//
//  ReflectionView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI
import SwiftData

struct ReflectionView: View {
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: ReflectionViewModel

    private var dateEyebrow: String {
        Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()).uppercased()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("EVENING REFLECTION · \(dateEyebrow)")
                            .font(.caption.bold())
                            .tracking(0.8)
                            .foregroundStyle(.accentPrimary)
                        
                        Text("Evening Reflection")
                            .font(.largeTitle.bold())
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                            .frame(width: 36, height: 36)
                            .background(.surfaceSubtitle, in: Circle())
                    }
                    .accessibilityLabel("Cancel")
                }
                
                VStack(spacing: 12) {
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("HOW DO YOU FEEL TONIGHT?")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            HStack(alignment: .center, spacing: 12) {
                                ForEach(ReflectionMood.allCases, id: \.self) { feel in
                                    SelectionChip(
                                        title: feel.rawValue,
                                        isSelected: viewModel.mood == feel,
                                        showCheckmark: false,
                                        action: {
                                            viewModel.mood = feel
                                        }
                                    )
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("WHAT PULLED YOU IN?")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            FlowLayout(horizontalSpacing: 10, verticalSpacing: 10) {
                                ForEach(ScrollDriver.allCases, id: \.self) { reason in
                                    SelectionChip(
                                        title: reason.rawValue,
                                        isSelected: viewModel.driver == reason,
                                        showCheckmark: false,
                                        action: {
                                            viewModel.driver = reason
                                        }
                                    )
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("TOMORROW'S INTENTION · OPTIONAL")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            ZStack(alignment: .topLeading) {
                                if viewModel.intention.isEmpty {
                                    Text("e.g., Keep phone outside bedroom at 22:30")
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 8)
                                        .allowsHitTesting(false)
                                }

                                TextEditor(text: $viewModel.intention)
                                    .scrollContentBackground(.hidden)
                                    .frame(minHeight: 40, maxHeight: 80)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .background(.canvasPrimary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                viewModel.saveReflection()
                dismiss()
            } label: {
                Text("Save & View Today's AI Summary")
            }
            .buttonStyle(.primary)
            .clipShape(.capsule)
            .padding()
            .background(.canvasPrimary.opacity(0.95))
        }
        .background(.canvasPrimary)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let viewModel = ReflectionViewModel(modelContext: container.mainContext)

    return ReflectionView(viewModel: viewModel)
        .modelContainer(container)
}
