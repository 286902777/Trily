import Foundation

struct TravelActivityRecord: Hashable, Sendable {
    let id: UUID
    let hostMemberID: UUID
    let title: String
    let destination: String
    let imageName: String
    let startDate: Date
    let endDate: Date
    let minimumBudget: Int64
    let maximumBudget: Int64
    let capacity: Int64
    let participantCount: Int64
    let createdAt: Date
}
