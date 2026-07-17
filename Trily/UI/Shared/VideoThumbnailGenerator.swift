import AVFoundation
import UIKit

enum VideoThumbnailGenerator {
    static func thumbnail(from url: URL, maximumDimension: CGFloat = 1920) -> UIImage? {
        let asset = AVAsset(url: url)
        let generator = configuredGenerator(for: asset, limit: maximumDimension)
        guard let frame = try? generator.copyCGImage(at: .zero, actualTime: nil) else { return nil }
        return UIImage(cgImage: frame)
    }

    private static func configuredGenerator(for asset: AVAsset, limit: CGFloat) -> AVAssetImageGenerator {
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        generator.maximumSize = outputSize(for: asset, limit: limit)
        return generator
    }

    private static func outputSize(for asset: AVAsset, limit: CGFloat) -> CGSize {
        guard let track = asset.tracks(withMediaType: .video).first else { return square(limit) }
        let orientedSize = track.naturalSize.applying(track.preferredTransform)
        let source = CGSize(width: abs(orientedSize.width), height: abs(orientedSize.height))
        guard source.width > 0, source.height > 0 else { return square(limit) }

        let ratio = min(1, limit / max(source.width, source.height))
        return CGSize(width: source.width * ratio, height: source.height * ratio)
    }

    private static func square(_ side: CGFloat) -> CGSize {
        CGSize(width: side, height: side)
    }
}

enum LocalVideoStore {
    static let entryImagePrefix = "video:"

    static func isVideoIdentifier(_ imageName: String) -> Bool {
        imageName.hasPrefix(entryImagePrefix)
    }

    static func saveSelectedVideo(from sourceURL: URL) throws -> URL {
        let fileManager = FileManager.default
        let documentsURL = try fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let videosDirectoryURL = documentsURL.appendingPathComponent("UploadVideos", isDirectory: true)

        if !fileManager.fileExists(atPath: videosDirectoryURL.path) {
            try fileManager.createDirectory(at: videosDirectoryURL, withIntermediateDirectories: true)
        }

        let fileExtension = sourceURL.pathExtension.isEmpty ? "mov" : sourceURL.pathExtension
        let destinationURL = videosDirectoryURL.appendingPathComponent("\(UUID().uuidString).\(fileExtension)")
        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }
        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        return destinationURL
    }

    static func localVideoURL(from imageName: String) -> URL? {
        guard imageName.hasPrefix(entryImagePrefix) else { return nil }
        let fileName = String(imageName.dropFirst(entryImagePrefix.count))
        guard !fileName.isEmpty else {
            return nil
        }

        if let bundleURL = Bundle.main.url(
            forResource: (fileName as NSString).deletingPathExtension,
            withExtension: (fileName as NSString).pathExtension,
            subdirectory: "Data/Mp"
        ) ?? Bundle.main.url(
            forResource: (fileName as NSString).deletingPathExtension,
            withExtension: (fileName as NSString).pathExtension
        ) {
            return bundleURL
        }

        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }

        let fileURL = documentsURL
            .appendingPathComponent("UploadVideos", isDirectory: true)
            .appendingPathComponent(fileName)

        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        return fileURL
    }
}
