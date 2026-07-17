import UIKit

enum LocalImageStore {
    static let entryImagePrefix = "image:"
    static let entryImagesPrefix = "images:"

    static func saveSelectedImage(_ image: UIImage) throws -> String {
        let fileManager = FileManager.default
        let documentsURL = try fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let imagesDirectoryURL = documentsURL.appendingPathComponent("UploadImages", isDirectory: true)

        if !fileManager.fileExists(atPath: imagesDirectoryURL.path) {
            try fileManager.createDirectory(at: imagesDirectoryURL, withIntermediateDirectories: true)
        }

        let fileName = "\(UUID().uuidString).jpg"
        let destinationURL = imagesDirectoryURL.appendingPathComponent(fileName)
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try imageData.write(to: destinationURL, options: .atomic)
        return fileName
    }

    static func image(from imageName: String) -> UIImage? {
        images(from: imageName).first
    }

    static func images(from imageName: String) -> [UIImage] {
        imageFileNames(from: imageName).compactMap { fileName in
            guard let imageURL = localImageURL(for: fileName) else { return nil }
            return UIImage(contentsOfFile: imageURL.path)
        }
    }

    static func entryIdentifier(for imageFileNames: [String]) -> String {
        guard imageFileNames.count > 1 else {
            return entryImagePrefix + (imageFileNames.first ?? "")
        }
        return entryImagesPrefix + imageFileNames.joined(separator: "|")
    }

    static func entryImageIdentifiers(from imageName: String) -> [String] {
        let fileNames = imageFileNames(from: imageName)
        guard !fileNames.isEmpty else { return [imageName] }
        return fileNames.map { entryImagePrefix + $0 }
    }

    static func localImageURL(from imageName: String) -> URL? {
        guard let fileName = imageFileNames(from: imageName).first else { return nil }
        return localImageURL(for: fileName)
    }

    private static func imageFileNames(from imageName: String) -> [String] {
        if imageName.hasPrefix(entryImagesPrefix) {
            return String(imageName.dropFirst(entryImagesPrefix.count))
                .split(separator: "|")
                .map(String.init)
        }
        guard imageName.hasPrefix(entryImagePrefix) else { return [] }
        let fileName = String(imageName.dropFirst(entryImagePrefix.count))
        return fileName.isEmpty ? [] : [fileName]
    }

    private static func localImageURL(for fileName: String) -> URL? {
        guard !fileName.isEmpty,
              let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }

        let fileURL = documentsURL
            .appendingPathComponent("UploadImages", isDirectory: true)
            .appendingPathComponent(fileName)

        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        return fileURL
    }
}
