import CoreData
import Foundation

final class TravelActivityRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func hasActivities() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func fetchActivities(currentMemberID: UUID) throws -> [TravelActivityRecord] {
        let blockedMemberIDs = try blockedMemberIDs(for: currentMemberID)
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        if !blockedMemberIDs.isEmpty {
            request.predicate = NSPredicate(format: "NOT (hostMemberID IN %@)", blockedMemberIDs)
        }
        request.sortDescriptors = [NSSortDescriptor(key: "startDate", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func activity(id: UUID) throws -> TravelActivityRecord? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first.map(record(from:))
    }

    func joinedActivityIDs(memberID: UUID) throws -> Set<UUID> {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityJoinEntity")
        request.predicate = NSPredicate(format: "memberID == %@", memberID as CVarArg)
        return Set(try context.fetch(request).compactMap { $0.value(forKey: "activityID") as? UUID })
    }

    func createSeedActivity(
        hostMemberID: UUID,
        title: String,
        destination: String,
        imageName: String,
        startDate: Date,
        endDate: Date,
        minimumBudget: Int64,
        maximumBudget: Int64,
        capacity: Int64,
        participantCount: Int64
    ) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "hostMemberID == %@", hostMemberID as CVarArg),
            NSPredicate(format: "title == %@", title)
        ])
        request.fetchLimit = 1
        guard try context.count(for: request) == 0 else { return }

        let object = NSEntityDescription.insertNewObject(forEntityName: "TravelActivityEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(hostMemberID, forKey: "hostMemberID")
        object.setValue(title, forKey: "title")
        object.setValue(destination, forKey: "destination")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(startDate, forKey: "startDate")
        object.setValue(endDate, forKey: "endDate")
        object.setValue(minimumBudget, forKey: "minimumBudget")
        object.setValue(maximumBudget, forKey: "maximumBudget")
        object.setValue(capacity, forKey: "capacity")
        object.setValue(participantCount, forKey: "participantCount")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
    }

    @discardableResult
    func createActivity(
        hostMemberID: UUID,
        title: String,
        destination: String,
        imageName: String,
        startDate: Date,
        endDate: Date,
        minimumBudget: Int64,
        maximumBudget: Int64,
        capacity: Int64
    ) throws -> TravelActivityRecord {
        let object = NSEntityDescription.insertNewObject(forEntityName: "TravelActivityEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(hostMemberID, forKey: "hostMemberID")
        object.setValue(title, forKey: "title")
        object.setValue(destination, forKey: "destination")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(startDate, forKey: "startDate")
        object.setValue(endDate, forKey: "endDate")
        object.setValue(minimumBudget, forKey: "minimumBudget")
        object.setValue(maximumBudget, forKey: "maximumBudget")
        object.setValue(capacity, forKey: "capacity")
        object.setValue(Int64(1), forKey: "participantCount")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
        return record(from: object)
    }

    @discardableResult
    func updateActivity(
        id: UUID,
        hostMemberID: UUID,
        title: String,
        destination: String,
        imageName: String,
        startDate: Date,
        endDate: Date,
        minimumBudget: Int64,
        maximumBudget: Int64,
        capacity: Int64
    ) throws -> TravelActivityRecord {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "id == %@", id as CVarArg),
            NSPredicate(format: "hostMemberID == %@", hostMemberID as CVarArg)
        ])
        request.fetchLimit = 1
        guard let object = try context.fetch(request).first else {
            throw RepositoryError.activityNotFound
        }

        let participantCount = object.value(forKey: "participantCount") as? Int64 ?? 1
        object.setValue(title, forKey: "title")
        object.setValue(destination, forKey: "destination")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(startDate, forKey: "startDate")
        object.setValue(endDate, forKey: "endDate")
        object.setValue(minimumBudget, forKey: "minimumBudget")
        object.setValue(maximumBudget, forKey: "maximumBudget")
        object.setValue(max(capacity, participantCount), forKey: "capacity")
        try context.save()
        return record(from: object)
    }

    @discardableResult
    func join(activityID: UUID, memberID: UUID) throws -> TravelActivityRecord {
        let activityRequest = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        activityRequest.predicate = NSPredicate(format: "id == %@", activityID as CVarArg)
        activityRequest.fetchLimit = 1
        guard let activity = try context.fetch(activityRequest).first else {
            throw RepositoryError.activityNotFound
        }

        let joinRequest = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityJoinEntity")
        joinRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "activityID == %@", activityID as CVarArg),
            NSPredicate(format: "memberID == %@", memberID as CVarArg)
        ])
        joinRequest.fetchLimit = 1
        guard try context.count(for: joinRequest) == 0 else {
            return record(from: activity)
        }

        let participantCount = activity.value(forKey: "participantCount") as? Int64 ?? 0
        let capacity = activity.value(forKey: "capacity") as? Int64 ?? 0
        guard participantCount < capacity else {
            throw RepositoryError.activityIsFull
        }

        let join = NSEntityDescription.insertNewObject(forEntityName: "TravelActivityJoinEntity", into: context)
        join.setValue(UUID(), forKey: "id")
        join.setValue(activityID, forKey: "activityID")
        join.setValue(memberID, forKey: "memberID")
        join.setValue(Date(), forKey: "createdAt")
        activity.setValue(participantCount + 1, forKey: "participantCount")
        try context.save()
        return record(from: activity)
    }

    private func blockedMemberIDs(for currentMemberID: UUID) throws -> [UUID] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", currentMemberID as CVarArg),
            NSPredicate(format: "type == %@", MemberRelationType.block.rawValue)
        ])
        return try context.fetch(request).compactMap { $0.value(forKey: "targetMemberID") as? UUID }
    }

    private func record(from object: NSManagedObject) -> TravelActivityRecord {
        TravelActivityRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            hostMemberID: object.value(forKey: "hostMemberID") as? UUID ?? UUID(),
            title: object.value(forKey: "title") as? String ?? "",
            destination: object.value(forKey: "destination") as? String ?? "",
            imageName: object.value(forKey: "imageName") as? String ?? "",
            startDate: object.value(forKey: "startDate") as? Date ?? Date(),
            endDate: object.value(forKey: "endDate") as? Date ?? Date(),
            minimumBudget: object.value(forKey: "minimumBudget") as? Int64 ?? 0,
            maximumBudget: object.value(forKey: "maximumBudget") as? Int64 ?? 0,
            capacity: object.value(forKey: "capacity") as? Int64 ?? 0,
            participantCount: object.value(forKey: "participantCount") as? Int64 ?? 0,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }

    enum RepositoryError: Error {
        case activityNotFound
        case activityIsFull
    }
}
