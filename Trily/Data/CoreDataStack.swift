import CoreData
import Foundation

final class CoreDataStack {
    let container: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "TrilyDataModel", managedObjectModel: Self.makeModel())

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            description.url = URL(fileURLWithPath: "/dev/null")
            container.persistentStoreDescriptions = [description]
        }

        container.persistentStoreDescriptions.forEach { description in
            description.shouldMigrateStoreAutomatically = true
            description.shouldInferMappingModelAutomatically = true
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data store failed to load: \(error)")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func saveContext() throws {
        guard viewContext.hasChanges else { return }
        try viewContext.save()
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        model.entities = [
            makeUserEntity(),
            makeUserRelationEntity(),
            makePostEntity(),
            makePostLikeEntity(),
            makeCommentEntity(),
            makeMessageThreadEntity(),
            makeMessageEntity()
        ]
        return model
    }

    private static func makeUserEntity() -> NSEntityDescription {
        entity(
            name: "UserEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("account", .stringAttributeType),
                attribute("email", .stringAttributeType),
                attribute("passwordHash", .stringAttributeType),
                attribute("displayName", .stringAttributeType),
                attribute("avatarName", .stringAttributeType),
                attribute("bio", .stringAttributeType),
                attribute("birthday", .stringAttributeType),
                attribute("location", .stringAttributeType),
                attribute("gender", .stringAttributeType),
                attribute("isGuest", .booleanAttributeType, optional: false, defaultValue: false),
                attribute("createdAt", .dateAttributeType),
                attribute("updatedAt", .dateAttributeType)
            ]
        )
    }

    private static func makeUserRelationEntity() -> NSEntityDescription {
        entity(
            name: "UserRelationEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("sourceUserID", .UUIDAttributeType, optional: false),
                attribute("targetUserID", .UUIDAttributeType, optional: false),
                attribute("type", .stringAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makePostEntity() -> NSEntityDescription {
        entity(
            name: "PostEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("authorID", .UUIDAttributeType, optional: false),
                attribute("postType", .stringAttributeType, optional: false, defaultValue: PostType.dynamic.rawValue),
                attribute("theme", .stringAttributeType, optional: false, defaultValue: "Theme"),
                attribute("content", .stringAttributeType, optional: false),
                attribute("imageName", .stringAttributeType),
                attribute("likeCount", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("commentCount", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("createdAt", .dateAttributeType),
                attribute("updatedAt", .dateAttributeType)
            ]
        )
    }

    private static func makePostLikeEntity() -> NSEntityDescription {
        entity(
            name: "PostLikeEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("postID", .UUIDAttributeType, optional: false),
                attribute("userID", .UUIDAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeCommentEntity() -> NSEntityDescription {
        entity(
            name: "CommentEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("postID", .UUIDAttributeType, optional: false),
                attribute("authorID", .UUIDAttributeType, optional: false),
                attribute("content", .stringAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeMessageThreadEntity() -> NSEntityDescription {
        entity(
            name: "MessageThreadEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("participantAID", .UUIDAttributeType, optional: false),
                attribute("participantBID", .UUIDAttributeType, optional: false),
                attribute("lastMessageText", .stringAttributeType),
                attribute("unreadCount", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("updatedAt", .dateAttributeType)
            ]
        )
    }

    private static func makeMessageEntity() -> NSEntityDescription {
        entity(
            name: "MessageEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("threadID", .UUIDAttributeType, optional: false),
                attribute("senderID", .UUIDAttributeType, optional: false),
                attribute("receiverID", .UUIDAttributeType, optional: false),
                attribute("text", .stringAttributeType, optional: false),
                attribute("isRead", .booleanAttributeType, optional: false, defaultValue: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func entity(name: String, attributes: [NSAttributeDescription]) -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = name
        entity.managedObjectClassName = "NSManagedObject"
        entity.properties = attributes
        return entity
    }

    private static func attribute(
        _ name: String,
        _ type: NSAttributeType,
        optional: Bool = true,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = optional
        attribute.defaultValue = defaultValue
        return attribute
    }
}
