import AVFoundation
import UIKit

enum VideoThumbnailGenerator {
    static func thumbnail(from url: URL, maximumDimension: CGFloat = 1920) -> UIImage? {
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        generator.maximumSize = maximumSize(for: asset, maximumDimension: maximumDimension)

        do {
            let imageRef = try generator.copyCGImage(
                at: .zero,
                actualTime: nil
            )
            return UIImage(cgImage: imageRef, scale: UIScreen.main.scale, orientation: .up)
        } catch {
            return nil
        }
    }

    private static func maximumSize(for asset: AVAsset, maximumDimension: CGFloat) -> CGSize {
        guard let track = asset.tracks(withMediaType: .video).first else {
            return CGSize(width: maximumDimension, height: maximumDimension)
        }

        let transformedSize = track.naturalSize.applying(track.preferredTransform)
        let width = abs(transformedSize.width)
        let height = abs(transformedSize.height)
        guard width > 0, height > 0 else {
            return CGSize(width: maximumDimension, height: maximumDimension)
        }

        let scale = min(maximumDimension / max(width, height), 1)
        return CGSize(width: width * scale, height: height * scale)
    }
}

enum LocalVideoStore {
    static let postImagePrefix = "video:"

    static func isVideoIdentifier(_ imageName: String) -> Bool {
        imageName.hasPrefix(postImagePrefix)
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
        guard imageName.hasPrefix(postImagePrefix) else { return nil }
        let fileName = String(imageName.dropFirst(postImagePrefix.count))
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
