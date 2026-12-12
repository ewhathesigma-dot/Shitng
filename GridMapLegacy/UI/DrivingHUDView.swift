import SwiftUI

struct DrivingHUDView: View {
    @Binding var showDebug: Bool
    @Binding var followCamera: Bool
    @Binding var highQuality: Bool
    @Binding var steerLeft: Bool
    @Binding var steerRight: Bool
    @Binding var throttle: Bool
    @Binding var brake: Bool
    @Binding var handbrake: Bool
    let onReset: () -> Void
    let onImpulse: () -> Void

    var body: some View {
        ZStack {
            VStack {
                HStack(spacing: 10) {
                    actionButton("Reset", action: onReset)
                    actionButton("Impulse", action: onImpulse)
                    settingToggle("Debug", isOn: $showDebug)
                    settingToggle("Camera", isOn: $followCamera)
                    settingToggle("High quality", isOn: $highQuality)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 8)
                Spacer()
            }

            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    HStack(spacing: 18) {
                        holdButton(isPressed: $steerLeft, symbol: "arrowtriangle.left.fill")
                        holdButton(isPressed: $steerRight, symbol: "arrowtriangle.right.fill")
                    }
                    .padding(.leading, 24)
                    .padding(.bottom, 20)

                    Spacer()

                    HStack(alignment: .bottom, spacing: 12) {
                        Button { handbrake.toggle() } label: {
                            Circle()
                                .stroke(handbrake ? Color.red : Color.white, lineWidth: 2)
                                .frame(width: 44, height: 44)
                                .overlay(Text("P").font(.headline.bold())
                                    .foregroundStyle(handbrake ? .red : .white))
                        }
                        holdPedal(isPressed: $brake, width: 62, height: 76, active: .red)
                        holdPedal(isPressed: $throttle, width: 46, height: 116, active: .green)
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 18)
                }
            }
        }
    }

    private func actionButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.subheadline.bold())
            .padding(.horizontal, 13)
            .padding(.vertical, 7)
            .background(.blue, in: Capsule())
            .foregroundStyle(.white)
    }

    private func settingToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 4) {
            Toggle(title, isOn: isOn).labelsHidden()
            Text(title).font(.caption.weight(.medium)).foregroundStyle(.white)
        }
    }

    private func holdButton(isPressed: Binding<Bool>, symbol: String) -> some View {
        HoldButton(isPressed: isPressed) {
            Image(systemName: symbol)
                .font(.system(size: 29, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 66, height: 66)
                .background(.black.opacity(0.4), in: Circle())
        }
    }

    private func holdPedal(isPressed: Binding<Bool>, width: CGFloat, height: CGFloat,
                           active: Color) -> some View {
        HoldButton(isPressed: isPressed) {
            RoundedRectangle(cornerRadius: 10)
                .fill(isPressed.wrappedValue ? active.opacity(0.85) : Color.white.opacity(0.82))
                .frame(width: width, height: height)
                .overlay(PedalHoles(rows: height > 90 ? 6 : 4,
                                    cols: width > 50 ? 3 : 2,
                                    dotColor: .black.opacity(0.35)))
        }
    }
}

private struct HoldButton<Content: View>: View {
    @Binding var isPressed: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .scaleEffect(isPressed ? 0.94 : 1)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false })
    }
}

private struct PedalHoles: View {
    let rows: Int
    let cols: Int
    let dotColor: Color

    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<rows, id: \.self) { _ in
                HStack(spacing: 8) {
                    ForEach(0..<cols, id: \.self) { _ in
                        Circle().fill(dotColor).frame(width: 5, height: 5)
                    }
                }
            }
        }
    }
}
