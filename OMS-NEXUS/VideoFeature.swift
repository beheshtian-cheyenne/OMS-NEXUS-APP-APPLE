//
//  VideoFeature.swift
//  OMS-NEXUS
//
//  Created by Codex on 3/19/26.
//

import AVKit
import UIKit
import SwiftUI

struct VideoEntry: Identifiable, Codable, Hashable {
    let slug: String
    let title: String
    let description: String
    let tags: [String]
    let duration: String
    let videoURL: URL

    var id: String { slug }
}

enum VideoLibrary {
    static let videos: [VideoEntry] = loadVideos()

    static func video(with slug: String) -> VideoEntry? {
        videos.first { $0.slug == slug }
    }

    private static func loadVideos() -> [VideoEntry] {
        let url = Bundle.main.url(
            forResource: "videos",
            withExtension: "json",
            subdirectory: "content"
        ) ?? Bundle.main.url(forResource: "videos", withExtension: "json")

        guard let url else { return [] }

        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([VideoEntry].self, from: data)
        } catch {
            assertionFailure("Failed to load videos.json: \(error)")
            return []
        }
    }
}

struct VideoListScreen: View {
    let openVideo: (String) -> Void
    @State private var searchText = ""

    private var filteredVideos: [VideoEntry] {
        VideoLibrary.videos.filter { video in
            if searchText.isEmpty { return true }
            let haystack = "\(video.title) \(video.tags.joined(separator: " "))"
            return haystack.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                searchBar
                resultsSummary

                if filteredVideos.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredVideos) { video in
                            Button {
                                openVideo(video.slug)
                            } label: {
                                VideoCard(video: video)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.92, green: 0.95, blue: 0.99)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle("Videos")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            AnimatedVideoBackdrop()
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            LinearGradient(
                colors: [Color.black.opacity(0.10), Color.black.opacity(0.02), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("Surgical Video Library")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)

                Text("Browse concise, case-ready surgical teaching videos organized for fast clinical review.")
                    .font(.system(size: 17))
                    .foregroundStyle(.white.opacity(0.88))
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search videos by title or tag...", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }

    private var resultsSummary: some View {
        Text("\(filteredVideos.count) video\(filteredVideos.count == 1 ? "" : "s")")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("No videos found")
                .font(.title3.bold())
                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.24))
            Text("Try a different title or tag.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct VideoDetailScreen: View {
    let video: VideoEntry
    let openVideo: (String) -> Void

    private var relatedVideos: [VideoEntry] {
        VideoLibrary.videos.filter { $0.slug != video.slug }.prefix(3).map { $0 }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color(red: 0.92, green: 0.95, blue: 0.99)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            AnimatedVideoBackdrop()
                .opacity(0.28)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    breadcrumb
                    VideoPlayer(url: video.videoURL, title: video.title)
                    metadata
                    descriptionCard

                    if !relatedVideos.isEmpty {
                        relatedSection
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(video.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var breadcrumb: some View {
        Text("/videos/\(video.slug)")
            .font(.caption.weight(.semibold))
            .tracking(1.2)
            .foregroundStyle(.secondary)
    }

    private var metadata: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(video.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.24))

            HStack(spacing: 10) {
                Label(video.duration, systemImage: "clock")
                Label("\(video.tags.count) tags", systemImage: "tag")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)

            VideoTagList(tags: video.tags)
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Overview")
                .font(.title3.bold())
                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.24))
            Text(video.description)
                .font(.system(size: 17))
                .foregroundStyle(Color(red: 0.31, green: 0.38, blue: 0.50))
                .lineSpacing(5)
        }
        .padding(20)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }

    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Related Videos")
                .font(.title3.bold())
                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.24))

            ForEach(relatedVideos) { related in
                Button {
                    openVideo(related.slug)
                } label: {
                    VideoCard(video: related)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct VideoCard: View {
    let video: VideoEntry

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.14, green: 0.29, blue: 0.92), Color(red: 0.04, green: 0.63, blue: 0.86)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: "play.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 86, height: 86)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(video.title)
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.24))
                        Text(video.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    Spacer()

                    Text(video.duration)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(red: 0.94, green: 0.96, blue: 0.99), in: Capsule())
                }

                VideoTagList(tags: Array(video.tags.prefix(3)))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }
}

struct VideoPlayer: View {
    let title: String
    @State private var player: AVPlayer
    @State private var isFullscreenPresented = false

    init(url: URL, title: String) {
        self.title = title
        _player = State(initialValue: AVPlayer(url: url))
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            AVKit.VideoPlayer(player: player)
                .frame(maxWidth: .infinity)
                .aspectRatio(16 / 9, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            Button {
                isFullscreenPresented = true
            } label: {
                Label("Fullscreen", systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.65), in: Capsule())
            }
            .padding(12)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
        .fullScreenCover(isPresented: $isFullscreenPresented) {
            VideoFullscreenScreen(player: player, title: title)
        }
        .onDisappear {
            player.pause()
        }
    }
}

struct VideoTagList: View {
    let tags: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.14, green: 0.29, blue: 0.92))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(red: 0.93, green: 0.96, blue: 1.0), in: Capsule())
                }
            }
        }
    }
}

private struct VideoFullscreenScreen: View {
    @Environment(\.dismiss) private var dismiss
    let player: AVPlayer
    let title: String

    var body: some View {
        ZStack(alignment: .topTrailing) {
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.04, blue: 0.12),
                    Color(red: 0.03, green: 0.12, blue: 0.26)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            AnimatedVideoBackdrop()
                .opacity(0.45)
                .ignoresSafeArea()

            AVKit.VideoPlayer(player: player)
                .ignoresSafeArea()
                .onAppear {
                    player.play()
                    forceLandscapeDefault()
                }
                .onDisappear {
                    player.pause()
                }

            VStack {
                Spacer()
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                }
                .padding(16)
            }

            Button {
                dismiss()
            } label: {
                Label("Close", systemImage: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.65), in: Capsule())
            }
            .padding(16)
        }
    }

    private func forceLandscapeDefault() {
        DispatchQueue.main.async {
            UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
            setOrientationRefresh()
        }
    }

    private func setOrientationRefresh() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first,
           let root = window.rootViewController {
            root.setNeedsUpdateOfSupportedInterfaceOrientations()
        }
    }
}

struct AnimatedVideoBackdrop: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            backdropLayer(time: timeline.date.timeIntervalSinceReferenceDate)
        }
    }

    @ViewBuilder
    private func backdropLayer(time: TimeInterval) -> some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.02, green: 0.08, blue: 0.24),
                        Color(red: 0.06, green: 0.16, blue: 0.38),
                        Color(red: 0.12, green: 0.34, blue: 0.64)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                halo(
                    color: .cyan.opacity(0.26),
                    diameter: min(size.width, size.height) * 0.42,
                    x: size.width * 0.20 + CGFloat(sin(time * 0.6)) * 26,
                    y: size.height * 0.28 + CGFloat(cos(time * 0.5)) * 20
                )

                halo(
                    color: .blue.opacity(0.22),
                    diameter: min(size.width, size.height) * 0.34,
                    x: size.width * 0.78 + CGFloat(cos(time * 0.4)) * 22,
                    y: size.height * 0.24 + CGFloat(sin(time * 0.7)) * 18
                )

                halo(
                    color: .indigo.opacity(0.20),
                    diameter: min(size.width, size.height) * 0.38,
                    x: size.width * 0.58 + CGFloat(sin(time * 0.35)) * 20,
                    y: size.height * 0.72 + CGFloat(cos(time * 0.55)) * 24
                )

                gridLines(size: size, time: time)
            }
        }
    }

    private func halo(color: Color, diameter: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Circle()
            .fill(color)
            .frame(width: diameter, height: diameter)
            .blur(radius: 22)
            .position(x: x, y: y)
    }

    private func gridLines(size: CGSize, time: TimeInterval) -> some View {
        let streakOpacity = 0.08 + 0.05 * (0.5 + 0.5 * sin(time * 0.8))

        return Canvas { context, _ in
            for index in 0..<5 {
                let y = size.height * (0.18 + CGFloat(index) * 0.16)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y + 8))
                context.stroke(path, with: .color(Color.white.opacity(streakOpacity)), lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
    }
}
