import CoreData
import Foundation

final class PostRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func seedPostsIfNeeded(authorID: UUID) throws {
        guard try fetchPosts().isEmpty else { return }

        let samples = [
            "Polishing the first Trily experience today.",
            "The custom tab bar gives the product room to grow.",
            "The local Core Data schema is ready for users, posts, and messages."
        ]

        for (index, content) in samples.enumerated() {
            let now = Date().addingTimeInterval(TimeInterval(-index * 3_600))
            let object = NSEntityDescription.insertNewObject(forEntityName: "PostEntity", into: context)
            object.setValue(UUID(), forKey: "id")
            object.setValue(authorID, forKey: "authorID")
            object.setValue(content, forKey: "content")
            object.setValue("photo", forKey: "imageName")
            object.setValue(Int64(12 + index * 5), forKey: "likeCount")
            object.setValue(Int64(2 + index), forKey: "commentCount")
            object.setValue(now, forKey: "createdAt")
            object.setValue(now, forKey: "updatedAt")
        }

        try context.save()
    }

    func fetchPosts() throws -> [PostRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func createPost(authorID: UUID, content: String, videoFileName: String?) throws -> PostRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "PostEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(content, forKey: "content")
        object.setValue(videoFileName.map { "video:\($0)" } ?? "photo", forKey: "imageName")
        object.setValue(Int64(0), forKey: "likeCount")
        object.setValue(Int64(0), forKey: "commentCount")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    private func record(from object: NSManagedObject) -> PostRecord {
        PostRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            authorID: object.value(forKey: "authorID") as? UUID ?? UUID(),
            content: object.value(forKey: "content") as? String ?? "",
            imageName: object.value(forKey: "imageName") as? String ?? "photo",
            likeCount: object.value(forKey: "likeCount") as? Int64 ?? 0,
            commentCount: object.value(forKey: "commentCount") as? Int64 ?? 0,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }
}
