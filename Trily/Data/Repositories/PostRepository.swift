import CoreData
import Foundation

final class PostRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
        try? backfillLegacyPostTypes()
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
            object.setValue(PostType.dynamic.rawValue, forKey: "postType")
            object.setValue("Theme", forKey: "theme")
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

    func fetchPost(id: UUID) throws -> PostRecord? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first.map(record(from:))
    }

    func isPostLiked(postID: UUID, userID: UUID) throws -> Bool {
        try likeObject(postID: postID, userID: userID) != nil
    }

    @discardableResult
    func togglePostLike(postID: UUID, userID: UUID) throws -> PostLikeState {
        let postRequest = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        postRequest.predicate = NSPredicate(format: "id == %@", postID as CVarArg)
        postRequest.fetchLimit = 1
        guard let post = try context.fetch(postRequest).first else {
            throw RepositoryError.postNotFound
        }

        let storedCount = post.value(forKey: "likeCount") as? Int64 ?? 0
        let isLiked: Bool
        let updatedCount: Int64
        if let existingLike = try likeObject(postID: postID, userID: userID) {
            context.delete(existingLike)
            isLiked = false
            updatedCount = max(0, storedCount - 1)
        } else {
            let like = NSEntityDescription.insertNewObject(forEntityName: "PostLikeEntity", into: context)
            like.setValue(UUID(), forKey: "id")
            like.setValue(postID, forKey: "postID")
            like.setValue(userID, forKey: "userID")
            like.setValue(Date(), forKey: "createdAt")
            isLiked = true
            updatedCount = storedCount + 1
        }

        post.setValue(updatedCount, forKey: "likeCount")
        post.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return PostLikeState(postID: postID, userID: userID, isLiked: isLiked, likeCount: updatedCount)
    }

    func fetchHomePosts(currentUserID: UUID) throws -> [PostRecord] {
        let blockedUserIDs = try blockedUserIDs(for: currentUserID)
        var predicates = [
            NSPredicate(format: "postType == %@", PostType.dynamic.rawValue)
        ]
        if !blockedUserIDs.isEmpty {
            predicates.append(NSPredicate(format: "NOT (authorID IN %@)", blockedUserIDs))
        }

        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        return try context.fetch(request)
            .map(record(from:))
            .sorted { lhs, rhs in
                let lhsIsHot = lhs.likeCount >= 300
                let rhsIsHot = rhs.likeCount >= 300
                if lhsIsHot != rhsIsHot {
                    return lhsIsHot
                }
                return lhs.createdAt > rhs.createdAt
            }
    }

    func fetchFeedDynamics(currentUserID: UUID) throws -> [PostRecord] {
        var predicates = [
            NSPredicate(format: "postType == %@", PostType.video.rawValue)
        ]
        let blockedUserIDs = try blockedUserIDs(for: currentUserID)
        if !blockedUserIDs.isEmpty {
            predicates.append(NSPredicate(format: "NOT (authorID IN %@)", blockedUserIDs))
        }

        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func hasPosts() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func fetchPosts(authorID: UUID) throws -> [PostRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        request.predicate = NSPredicate(format: "authorID == %@", authorID as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func fetchImagePosts() throws -> [PostRecord] {
        try fetchPosts().filter { $0.type == .dynamic }
    }

    func fetchVideoPosts() throws -> [PostRecord] {
        try fetchPosts().filter { $0.type == .video }
    }

    func createVideoPost(
        authorID: UUID,
        content: String,
        videoFileName: String,
        theme: String = "Video"
    ) throws -> PostRecord {
        try validateAuthor(id: authorID)
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "PostEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(PostType.video.rawValue, forKey: "postType")
        object.setValue(normalizedTheme(theme), forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(LocalVideoStore.postImagePrefix + videoFileName, forKey: "imageName")
        object.setValue(Int64(0), forKey: "likeCount")
        object.setValue(Int64(0), forKey: "commentCount")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createDynamicPost(
        authorID: UUID,
        theme: String,
        content: String,
        imageFileNames: [String]
    ) throws -> PostRecord {
        try validateAuthor(id: authorID)
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "PostEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(PostType.dynamic.rawValue, forKey: "postType")
        object.setValue(normalizedTheme(theme), forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(LocalImageStore.postIdentifier(for: imageFileNames), forKey: "imageName")
        object.setValue(Int64(0), forKey: "likeCount")
        object.setValue(Int64(0), forKey: "commentCount")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createSeedPost(
        authorID: UUID,
        theme: String,
        content: String,
        imageName: String,
        likeCount: Int64,
        commentCount: Int64,
        createdAt: Date
    ) throws -> PostRecord {
        let object = NSEntityDescription.insertNewObject(forEntityName: "PostEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(postType(for: imageName).rawValue, forKey: "postType")
        object.setValue(theme, forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(likeCount, forKey: "likeCount")
        object.setValue(commentCount, forKey: "commentCount")
        object.setValue(createdAt, forKey: "createdAt")
        object.setValue(createdAt, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    private func blockedUserIDs(for currentUserID: UUID) throws -> [UUID] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceUserID == %@", currentUserID as CVarArg),
            NSPredicate(format: "type == %@", UserRelationType.block.rawValue)
        ])
        return try context.fetch(request).compactMap {
            $0.value(forKey: "targetUserID") as? UUID
        }
    }

    private func likeObject(postID: UUID, userID: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostLikeEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "postID == %@", postID as CVarArg),
            NSPredicate(format: "userID == %@", userID as CVarArg)
        ])
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func backfillLegacyPostTypes() throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PostEntity")
        var hasChanges = false
        for object in try context.fetch(request) {
            let imageName = object.value(forKey: "imageName") as? String ?? ""
            let expectedType = postType(for: imageName).rawValue
            if object.value(forKey: "postType") as? String != expectedType {
                object.setValue(expectedType, forKey: "postType")
                hasChanges = true
            }
        }
        if hasChanges {
            try context.save()
        }
    }

    private func postType(for imageName: String) -> PostType {
        LocalVideoStore.isVideoIdentifier(imageName) ? .video : .dynamic
    }

    private func validateAuthor(id authorID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "id == %@", authorID as CVarArg)
        request.fetchLimit = 1
        guard try context.count(for: request) > 0 else {
            throw RepositoryError.authorNotFound
        }
    }

    private func normalizedTheme(_ theme: String) -> String {
        let value = theme.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "Theme" : value
    }

    private func record(from object: NSManagedObject) -> PostRecord {
        let imageName = object.value(forKey: "imageName") as? String ?? "photo"
        let storedType = (object.value(forKey: "postType") as? String).flatMap(PostType.init(rawValue:))
        return PostRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            authorID: object.value(forKey: "authorID") as? UUID ?? UUID(),
            type: storedType ?? postType(for: imageName),
            theme: object.value(forKey: "theme") as? String ?? "Theme",
            content: object.value(forKey: "content") as? String ?? "",
            imageName: imageName,
            likeCount: object.value(forKey: "likeCount") as? Int64 ?? 0,
            commentCount: object.value(forKey: "commentCount") as? Int64 ?? 0,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }

    enum RepositoryError: Error {
        case authorNotFound
        case postNotFound
    }
}
