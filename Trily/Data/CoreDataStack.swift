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
            makeMemberEntity(),
            makeMemberRelationEntity(),
            makeEntryEntity(),
            makeEntryReactionEntity(),
            makeReplyEntity(),
            makeNoteThreadEntity(),
            makeNoteEntity(),
            makeTravelActivityEntity(),
            makeTravelActivityJoinEntity()
        ]
        return model
    }

    private static func makeMemberEntity() -> NSEntityDescription {
        entity(
            name: "MemberEntity",
            renamingIdentifier: "UserEntity",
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

    private static func makeMemberRelationEntity() -> NSEntityDescription {
        entity(
            name: "MemberRelationEntity",
            renamingIdentifier: "UserRelationEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("sourceMemberID", .UUIDAttributeType, optional: false, renamingIdentifier: "sourceUserID"),
                attribute("targetMemberID", .UUIDAttributeType, optional: false, renamingIdentifier: "targetUserID"),
                attribute("type", .stringAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeEntryEntity() -> NSEntityDescription {
        entity(
            name: "EntryEntity",
            renamingIdentifier: "PostEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("authorID", .UUIDAttributeType, optional: false),
                attribute("entryType", .stringAttributeType, optional: false, defaultValue: EntryType.dynamic.rawValue, renamingIdentifier: "postType"),
                attribute("theme", .stringAttributeType, optional: false, defaultValue: "Theme"),
                attribute("content", .stringAttributeType, optional: false),
                attribute("imageName", .stringAttributeType),
                attribute("reactionCount", .integer64AttributeType, optional: false, defaultValue: 0, renamingIdentifier: "likeCount"),
                attribute("replyCount", .integer64AttributeType, optional: false, defaultValue: 0, renamingIdentifier: "commentCount"),
                attribute("createdAt", .dateAttributeType),
                attribute("updatedAt", .dateAttributeType)
            ]
        )
    }

    private static func makeEntryReactionEntity() -> NSEntityDescription {
        entity(
            name: "EntryReactionEntity",
            renamingIdentifier: "PostLikeEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("entryID", .UUIDAttributeType, optional: false, renamingIdentifier: "postID"),
                attribute("memberID", .UUIDAttributeType, optional: false, renamingIdentifier: "userID"),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeReplyEntity() -> NSEntityDescription {
        entity(
            name: "ReplyEntity",
            renamingIdentifier: "CommentEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("entryID", .UUIDAttributeType, optional: false, renamingIdentifier: "postID"),
                attribute("authorID", .UUIDAttributeType, optional: false),
                attribute("content", .stringAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeNoteThreadEntity() -> NSEntityDescription {
        entity(
            name: "NoteThreadEntity",
            renamingIdentifier: "MessageThreadEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("participantAID", .UUIDAttributeType, optional: false),
                attribute("participantBID", .UUIDAttributeType, optional: false),
                attribute("lastNoteText", .stringAttributeType, renamingIdentifier: "lastMessageText"),
                attribute("unreadCount", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("updatedAt", .dateAttributeType)
            ]
        )
    }

    private static func makeNoteEntity() -> NSEntityDescription {
        entity(
            name: "NoteEntity",
            renamingIdentifier: "MessageEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("threadID", .UUIDAttributeType, optional: false),
                attribute("senderID", .UUIDAttributeType, optional: false),
                attribute("receiverID", .UUIDAttributeType, optional: false),
                attribute("text", .stringAttributeType, optional: false),
                attribute("imageName", .stringAttributeType),
                attribute("isRead", .booleanAttributeType, optional: false, defaultValue: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeTravelActivityEntity() -> NSEntityDescription {
        entity(
            name: "TravelActivityEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("hostMemberID", .UUIDAttributeType, optional: false),
                attribute("title", .stringAttributeType, optional: false),
                attribute("destination", .stringAttributeType, optional: false, defaultValue: ""),
                attribute("imageName", .stringAttributeType, optional: false),
                attribute("startDate", .dateAttributeType, optional: false),
                attribute("endDate", .dateAttributeType, optional: false),
                attribute("minimumBudget", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("maximumBudget", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("capacity", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("participantCount", .integer64AttributeType, optional: false, defaultValue: 0),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func makeTravelActivityJoinEntity() -> NSEntityDescription {
        entity(
            name: "TravelActivityJoinEntity",
            attributes: [
                attribute("id", .UUIDAttributeType, optional: false),
                attribute("activityID", .UUIDAttributeType, optional: false),
                attribute("memberID", .UUIDAttributeType, optional: false),
                attribute("createdAt", .dateAttributeType)
            ]
        )
    }

    private static func entity(
        name: String,
        renamingIdentifier: String? = nil,
        attributes: [NSAttributeDescription]
    ) -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = name
        entity.renamingIdentifier = renamingIdentifier
        entity.managedObjectClassName = "NSManagedObject"
        entity.properties = attributes
        return entity
    }

    private static func attribute(
        _ name: String,
        _ type: NSAttributeType,
        optional: Bool = true,
        defaultValue: Any? = nil,
        renamingIdentifier: String? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = optional
        attribute.defaultValue = defaultValue
        attribute.renamingIdentifier = renamingIdentifier
        return attribute
    }
}
