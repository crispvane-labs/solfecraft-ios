#if !SOLFECRAFT_XCODE_APP
import SolfecraftCore
#endif
import SwiftUI

struct HarmonyEarTrainingView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header & Mode Switcher
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Harmony & Ear Training", systemImage: "ear")
                            .font(.headline)
                        Spacer()
                        Text("\(store.earAccuracyPercent)% (\(store.earCorrect)/\(store.earTotal))")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.18)))
                    }

                    HStack(spacing: 8) {
                        ForEach(EarDrillMode.allCases) { mode in
                            Button(mode.title) {
                                store.selectEarMode(mode)
                            }
                            .buttonStyle(SolfecraftButtonStyle(compact: true))
                            .opacity(store.earDrillMode == mode ? 1.0 : 0.55)
                        }
                        Spacer()
                        Button(store.soundEnabled ? "Sound On" : "Muted") {
                            store.soundEnabled.toggle()
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                    }
                }
                .solfecraftCard(colorScheme: colorScheme)

                // Active Ear Question Card
                VStack(alignment: .leading, spacing: 12) {
                    Text(store.activeEarQuestion.promptTitle)
                        .font(.title3.bold())

                    HStack(spacing: 10) {
                        Button(store.earDrillMode == .triads ? "Play Chord" : "Play Interval") {
                            store.playCurrentEarQuestion(arpeggiated: store.earDrillMode == .intervals)
                        }
                        .buttonStyle(SolfecraftButtonStyle())
                        .frame(maxWidth: .infinity)

                        if store.earDrillMode == .triads {
                            Button("Arpeggiate") {
                                store.playCurrentEarQuestion(arpeggiated: true)
                            }
                            .buttonStyle(SolfecraftButtonStyle())
                        }
                    }

                    if let feedback = store.earFeedbackMessage {
                        Text(feedback)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(store.earFeedbackIsError ? .orange : .green)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(store.activeEarQuestion.options) { option in
                            Button(option.label) {
                                store.submitEarAnswer(optionId: option.id)
                            }
                            .buttonStyle(SolfecraftButtonStyle())
                            .frame(maxWidth: .infinity)
                            .disabled(store.earQuestionAnswered)
                        }
                    }

                    if store.earQuestionAnswered {
                        Button("Next Question") {
                            store.nextEarQuestion()
                        }
                        .buttonStyle(SolfecraftButtonStyle())
                        .frame(maxWidth: .infinity)
                    }
                }
                .solfecraftCard(colorScheme: colorScheme)
            }
            .padding()
        }
    }
}
