import SwiftUI

struct ContentView: View {
    @State private var target = CGPoint(x: 200, y: 400)
    @State private var segments: [CGPoint] = []

    private let segmentCount = 32
    private let segmentSpacing: CGFloat = 12

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea()

                TimelineView(.animation) { _ in
                    Canvas { context, size in
                        drawSquirmle(
                            context: &context,
                            size: size
                        )
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            target = value.location
                        }
                )
                .onAppear {
                    let center = CGPoint(
                        x: geometry.size.width / 2,
                        y: geometry.size.height / 2
                    )

                    target = center

                    if segments.isEmpty {
                        segments = Array(
                            repeating: center,
                            count: segmentCount
                        )
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func drawSquirmle(
        context: inout GraphicsContext,
        size: CGSize
    ) {
        guard !segments.isEmpty else {
            return
        }

        // Draw the body without modifying state.
        for i in stride(
            from: segments.count - 1,
            through: 0,
            by: -1
        ) {
            let point = segments[i]

            let progress = CGFloat(i) /
                CGFloat(max(1, segments.count - 1))

            let radius =
                7.0 +
                (1.0 - progress) * 10.0

            var circle = Path()

            circle.addEllipse(
                in: CGRect(
                    x: point.x - radius,
                    y: point.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
            )

            context.fill(
                circle,
                with: .color(
                    .white.opacity(
                        0.45 +
                        (1.0 - progress) * 0.45
                    )
                )
            )
        }

        // Draw eyes.
        let head = segments[0]

        let lookX = target.x - head.x
        let lookY = target.y - head.y

        let length = max(
            1,
            sqrt(
                lookX * lookX +
                lookY * lookY
            )
        )

        let eyeOffsetX = lookX / length * 3
        let eyeOffsetY = lookY / length * 3

        for side in [-1.0, 1.0] {
            var eye = Path()

            eye.addEllipse(
                in: CGRect(
                    x: head.x
                        - 8
                        + side * 6
                        + eyeOffsetX,

                    y: head.y
                        - 8
                        + eyeOffsetY,

                    width: 7,
                    height: 7
                )
            )

            context.fill(
                eye,
                with: .color(.black)
            )
        }
    }
}
