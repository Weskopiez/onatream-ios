import SwiftUI
import AVKit

struct ContentView: View {
    @State private var channels: [Channel] = []
    @State private var player = AVPlayer()
    @State private var playerViewController = AVPlayerViewController()

    var body: some View {
        NavigationView {
            VStack {
                if channels.isEmpty {
                    ProgressView("Loading channels…")
                        .task { await loadChannels() }
                } else {
                    List(channels) { channel in
                        HStack {
                            AsyncImage(url: channel.logoURL) { phase in
                                switch phase {
                                case .success(let image):
                                    image.resizable().aspectRatio(contentMode: .fit)
                                        .frame(width: 40, height: 40)
                                        .cornerRadius(5)
                                case .empty:
                                    ProgressView()
                                case .failure:
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundColor(.red)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            Text(channel.name)
                                .font(.headline)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            player.replaceItem(with: AVPlayerItem(url: channel.streamURL))
                            playerViewController.player = player
                            playerViewController.player?.play()
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Onstream")
            .fullScreenCover(isPresented: .constant(player.currentItem != nil)) {
                PlayerViewControllerWrapper(player: player)
            }
        }
        .onAppear {
            playerViewController.showsPlaybackControls = true
        }
    }

    func loadChannels() async {
        // Placeholder – replace with actual URL or bundle resource
        guard let url = URL(string: "https://example.com/channels.json") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode([Channel].self, from: data)
            self.channels = decoded
        } catch {
            print("Failed to load channels: \(error)")
        }
    }
}

// Helper that wraps AVPlayerViewController as a SwiftUI view
struct PlayerViewControllerWrapper: UIViewControllerRepresentable {
    let player: AVPlayer
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        vc.player = player
        vc.videoGravity = .resizeAspectFill
        return vc
    }
    func updateUIViewController(_ vc: AVPlayerViewController, context: Context) {}
}
