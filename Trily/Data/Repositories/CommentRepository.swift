import CoreData
import Foundation

final class CommentRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func fetchComments(postID: UUID) throws -> [CommentRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "CommentEntity")
        request.predicate = NSPredicate(format: "postID == %@", postID as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func commentCount(postID: UUID) throws -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "CommentEntity")
        request.predicate = NSPredicate(format: "postID == %@", postID as CVarArg)
        return try context.count(for: request)
    }

    @discardableResult
    func createComment(postID: UUID, authorID: UUID, content: String, createdAt: Date = Date()) throws -> CommentRecord {
        let object = NSEntityDescription.insertNewObject(forEntityName: "CommentEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(postID, forKey: "postID")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(content, forKey: "content")
        object.setValue(createdAt, forKey: "createdAt")
        try updatePostCommentCount(postID: postID)
        try context.save()
        return record(from: object)
    }

    private func updatePostCommentCount(postID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.predicate = NSPredicate(format: "id == %@", postID as CVarArg)
        request.fetchLimit = 1
        guard let post = try context.fetch(request).first else { return }

        let count = try commentCount(postID: postID)
        post.setValue(Int64(count), forKey: "commentCount")
        post.setValue(Date(), forKey: "updatedAt")
    }

    private func record(from object: NSManagedObject) -> CommentRecord {
        CommentRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            postID: object.value(forKey: "postID") as? UUID ?? UUID(),
            authorID: object.value(forKey: "authorID") as? UUID ?? UUID(),
            content: object.value(forKey: "content") as? String ?? "",
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }
}
