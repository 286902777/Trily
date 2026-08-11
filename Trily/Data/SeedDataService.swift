import Foundation

@MainActor
final class SeedDataService {
    private enum Constants {
        static let currentMemberSocialSeedKeyPrefix = "didSeedTrilyCurrentMemberSocialDataV1."
        static let mayaConversationSeedKeyPrefix = "didSeedTrilyMayaConversationV2."
    }

    private static let seedRows: [[String: Any]] = [
        [
            "name": "Maya",
            "avatr": "Maya.jpg",
            "video": "Maya.mp4",
            "theme": "Snap",
            "bio": "Collecting sea breezes, cafe stops, and stories from every city.",
            "des": "Standing at the railing, the sea breeze carries every worry away.",
            "commend": ["Who else gets this feeling of pure freedom?"],
            "dy": [
                [
                    "image": "Maya001.jpg",
                    "theme": "Snap",
                    "des": "Bring a paper map in Rome — getting lost becomes part of the adventure.",
                    "commend": ["Rome is made for slow wandering."]
                ],
                [
                    "image": "Maya002.jpg",
                    "theme": "Snap",
                    "des": "Sunshine, coffee, perfect weather. Today's mood is a 10/10.",
                    "commend": ["Loving the outfit!"]
                ],
                [
                    "image": "Maya003.jpg",
                    "theme": "Snap",
                    "des": "A Paris afternoon starts with a cup at Café Kitsuné.",
                    "commend": [String]()
                ]
            ]
        ],
        [
            "name": "Hazel",
            "avatr": "Hazel.png",
            "video": "Hazel.mp4",
            "theme": "Snap",
            "bio": "Slow mornings, coastal walks, and a camera always within reach.",
            "des": "The Barcelona sea breeze messed up my hair and blew away my worries.",
            "commend": ["The wind really said \"relax.\""],
            "dy": [[
                "image": "Hazel001.jpg",
                "theme": "Tale",
                "des": "Me and Myself.",
                "commend": [String]()
            ]]
        ],
        [
            "name": "Ciana",
            "avatr": "Ciana.jpg",
            "video": "Ciana.mp4",
            "theme": "Tip",
            "bio": "Packing light and sharing practical notes for the next adventure.",
            "des": "What to pack for Iceland in summer?",
            "commend": [String](),
            "dy": [[
                "image": "Ciana001.jpg",
                "theme": "Snap",
                "des": "Cheese fondue at the foot of the Swiss Alps — happiness is this simple.",
                "commend": ["That fondue pot looks so comforting!"]
            ]]
        ],
        [
            "name": "Elena",
            "avatr": "Elena.png",
            "video": "Elena.mp4",
            "theme": "Tale",
            "bio": "Finding quiet moments in wild places and writing them down.",
            "des": "Standing before the waterfall, I finally heard my own honest voice.",
            "commend": ["Nature really is the best healer."],
            "dy": [
                [
                    "image": "Elena001.jpg",
                    "theme": "Snap",
                    "des": "Summer in Paris, by the Seine",
                    "commend": [String]()
                ],
                [
                    "image": "Elena002.jpg",
                    "theme": "Tip",
                    "des": "5 smart packing and travel hacks to make every trip easier.",
                    "commend": ["Saved — re-reading this before my next trip."]
                ]
            ]
        ],
        [
            "name": "John",
            "avatr": "John.jpg",
            "video": "John.mp4",
            "theme": "Tip",
            "bio": "Taking the side streets and looking for the soul of each city.",
            "des": "Don't just chase the famous spots — a city's real character lives in its quiet corners.",
            "commend": ["So true. Skipping the crowds makes all the difference."],
            "dy": [
                [
                    "image": "John001.jpg",
                    "theme": "Tale",
                    "des": "Some views are meant to be taken in alone.",
                    "commend": [String]()
                ],
                [
                    "image": "John002.jpg",
                    "theme": "Snap",
                    "des": "Walking into a field of wildflowers, making quiet peace with the world.",
                    "commend": [String]()
                ]
            ]
        ],
        [
            "name": "Kai",
            "avatr": "Kai.jpg",
            "video": "Kai.mp4",
            "theme": "Snap",
            "bio": "Coffee, sunsets, and simple days worth remembering.",
            "des": "Enjoy the day!",
            "commend": [String](),
            "dy": [
                [
                    "image": "Kai001.jpg",
                    "theme": "Snap",
                    "des": "A corner café is the best seat for watching a city go by.",
                    "commend": [String]()
                ],
                [
                    "image": "Kai002.jpg",
                    "theme": "Snap",
                    "des": "A beach at sunset is perfect for thinking about absolutely nothing.",
                    "commend": [String]()
                ]
            ]
        ]
    ]

    private struct SeedMember {
        let row: [String: Any]
        let member: MemberRecord
    }

    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let noteRepository: NoteRepository
    private let travelActivityRepository: TravelActivityRepository
    private let defaults: UserDefaults

    init(
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        noteRepository: NoteRepository,
        travelActivityRepository: TravelActivityRepository,
        defaults: UserDefaults = .standard
    ) {
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.noteRepository = noteRepository
        self.travelActivityRepository = travelActivityRepository
        self.defaults = defaults
    }

    func seedAppDataIfNeeded() throws {
        let seedMembers = try seedMembers(from: Self.seedRows)
        if try !entryRepository.hasEntries() {
            try seedEntries(for: seedMembers)
        }
        try seedTravelActivitiesIfNeeded(for: seedMembers)
        try seedVideoRepliesIfNeeded(for: seedMembers)
        try seedImageRepliesIfNeeded(for: seedMembers)
    }

    func seedCurrentMemberDataIfNeeded(currentMember: MemberRecord) throws {
        let seedMembers = try seedMembers(from: Self.seedRows)

        if !currentMember.isGuest {
            let mayaConversationSeedKey = Constants.mayaConversationSeedKeyPrefix + currentMember.id.uuidString
            if !defaults.bool(forKey: mayaConversationSeedKey) {
                try seedNotesWithMaya(for: currentMember, seedMembers: seedMembers)
                defaults.set(true, forKey: mayaConversationSeedKey)
            }
        }

        let seedKey = Constants.currentMemberSocialSeedKeyPrefix + currentMember.id.uuidString
        guard !defaults.bool(forKey: seedKey) else { return }

        try seedRelations(for: seedMembers, currentMember: currentMember)
        try seedDynamicReactions(for: currentMember, seedMembers: seedMembers)
        defaults.set(true, forKey: seedKey)
    }

    private func seedMembers(from rows: [[String: Any]]) throws -> [SeedMember] {
        try rows.compactMap { row in
            let displayName = string(in: row, forKey: "name")
            guard !displayName.isEmpty else { return nil }

            let member = try memberRepository.createSeedMember(
                account: "seed-\(displayName.lowercased())@trily.local",
                email: "\(displayName)@gmail.com",
                displayName: displayName,
                avatarName: assetName(from: string(in: row, forKey: "avatr")),
                bio: string(in: row, forKey: "bio")
            )
            return SeedMember(row: row, member: member)
        }
    }

    private func seedEntries(for seedMembers: [SeedMember]) throws {
        var sequence: TimeInterval = 0
        for seedMember in seedMembers {
            sequence += 1
            try seedVideoEntry(from: seedMember.row, memberID: seedMember.member.id, sequence: sequence)

            for dynamic in dynamics(in: seedMember.row) {
                sequence += 1
                try seedImageEntry(from: dynamic, memberID: seedMember.member.id, sequence: sequence)
            }
        }
    }

    private func seedTravelActivitiesIfNeeded(for seedMembers: [SeedMember]) throws {
        let membersByName = Dictionary(
            uniqueKeysWithValues: seedMembers.map { ($0.member.displayName, $0.member) }
        )
        let now = Date()

        if let hazel = membersByName["Hazel"] {
            try travelActivityRepository.createSeedActivity(
                hostMemberID: hazel.id,
                title: "Kyoto Autumn Walk",
                destination: "Kyoto, Japan",
                imageName: "e7631c9388dcec11ed3c35f23b6e6f09",
                startDate: now,
                endDate: Calendar.current.date(byAdding: .day, value: 3, to: now) ?? now,
                minimumBudget: 400,
                maximumBudget: 600,
                capacity: 4,
                participantCount: 1
            )
        }

        if let ciana = membersByName["Ciana"] {
            let startDate = Calendar.current.date(byAdding: .day, value: 15, to: now) ?? now
            try travelActivityRepository.createSeedActivity(
                hostMemberID: ciana.id,
                title: "Bali Surf & Chill",
                destination: "Bali, Indonesia",
                imageName: "9119baad467e88a5b28659a9cd060e6d",
                startDate: startDate,
                endDate: Calendar.current.date(byAdding: .day, value: 4, to: startDate) ?? startDate,
                minimumBudget: 500,
                maximumBudget: 800,
                capacity: 3,
                participantCount: 1
            )
        }
    }

    private func seedVideoRepliesIfNeeded(for seedMembers: [SeedMember]) throws {
        guard !seedMembers.isEmpty else { return }

        for seedMember in seedMembers {
            let videoReplies = replies(in: seedMember.row)
            guard !videoReplies.isEmpty else { continue }

            let videoContent = string(in: seedMember.row, forKey: "des")
            let videoEntry = try entryRepository.fetchEntries(authorID: seedMember.member.id).first {
                $0.type == .video && $0.content == videoContent
            }
            guard let videoEntry, try replyRepository.replyCount(entryID: videoEntry.id) == 0 else {
                continue
            }

            try seedReplies(
                videoReplies,
                entry: videoEntry,
                entryAuthorID: seedMember.member.id,
                seedMembers: seedMembers
            )
        }
    }

    private func seedImageRepliesIfNeeded(for seedMembers: [SeedMember]) throws {
        guard !seedMembers.isEmpty else { return }

        for seedMember in seedMembers {
            for dynamic in dynamics(in: seedMember.row) {
                let dynamicReplies = replies(in: dynamic)
                let content = string(in: dynamic, forKey: "des")
                guard !dynamicReplies.isEmpty, !content.isEmpty else { continue }

                let entry = try entryRepository.fetchEntries(authorID: seedMember.member.id).first {
                    $0.type == .dynamic && $0.content == content
                }
                guard let entry, try replyRepository.replyCount(entryID: entry.id) == 0 else {
                    continue
                }

                try seedReplies(
                    dynamicReplies,
                    entry: entry,
                    entryAuthorID: seedMember.member.id,
                    seedMembers: seedMembers
                )
            }
        }
    }

    private func seedReplies(
        _ replies: [String],
        entry: EntryRecord,
        entryAuthorID: UUID,
        seedMembers: [SeedMember]
    ) throws {
        let replyers = seedMembers.map(\.member).filter { $0.id != entryAuthorID }
        guard !replyers.isEmpty else { return }

        for (index, reply) in replies.enumerated() {
            guard let replyer = replyers.randomElement() else { continue }
            try replyRepository.createReply(
                entryID: entry.id,
                authorID: replyer.id,
                content: reply,
                createdAt: entry.createdAt.addingTimeInterval(TimeInterval((index + 1) * 120))
            )
        }
    }

    private func seedRelations(for seedMembers: [SeedMember], currentMember: MemberRecord) throws {
        let candidates = seedMembers.map(\.member).filter { $0.id != currentMember.id }
        guard !candidates.isEmpty else { return }

        for member in candidates.prefix(3) {
            try memberRepository.createRelation(
                from: currentMember.id,
                to: member.id,
                type: .connect
            )
        }

        for member in candidates.suffix(3) {
            try memberRepository.createRelation(
                from: member.id,
                to: currentMember.id,
                type: .connect
            )
        }
    }

    private func seedDynamicReactions(for currentMember: MemberRecord, seedMembers: [SeedMember]) throws {
        let dynamicEntries = try seedMembers
            .filter { $0.member.id != currentMember.id }
            .flatMap { try entryRepository.fetchEntries(authorID: $0.member.id) }
            .filter { $0.type == .dynamic }
            .sorted { $0.createdAt > $1.createdAt }

        for (index, entry) in dynamicEntries.prefix(3).enumerated() {
            try entryRepository.createSeedReactionIfNeeded(
                entryID: entry.id,
                memberID: currentMember.id,
                createdAt: seedDate(sequence: 90 + TimeInterval(index))
            )
        }
    }

    private func seedNotesWithMaya(for currentMember: MemberRecord, seedMembers: [SeedMember]) throws {
        let maya = seedMembers.first { $0.member.displayName == "Maya" }?.member
        let partner = maya?.id == currentMember.id
            ? seedMembers.first { $0.member.id != currentMember.id }?.member
            : maya
        guard let partner else { return }

        try memberRepository.createRelation(
            from: currentMember.id,
            to: partner.id,
            type: .connect
        )
        try memberRepository.createRelation(
            from: partner.id,
            to: currentMember.id,
            type: .connect
        )

        let baseDate = seedDate(sequence: 80)
        let notes = [
            NoteRepository.SeedNote(
                senderID: partner.id,
                receiverID: currentMember.id,
                text: "Hi! I saw your travel entry and wanted to say hello.",
                isRead: false,
                createdAt: baseDate
            ),
            NoteRepository.SeedNote(
                senderID: currentMember.id,
                receiverID: partner.id,
                text: "Thanks, \(partner.displayName). I'm glad you enjoyed it.",
                isRead: true,
                createdAt: baseDate.addingTimeInterval(90)
            ),
            NoteRepository.SeedNote(
                senderID: partner.id,
                receiverID: currentMember.id,
                text: "Your video is really wonderful. Let's share more travel stories soon.",
                isRead: false,
                createdAt: baseDate.addingTimeInterval(180)
            )
        ]
        try noteRepository.createSeedThread(
            participantAID: currentMember.id,
            participantBID: partner.id,
            notes: notes
        )
    }

    private func seedVideoEntry(from row: [String: Any], memberID: UUID, sequence: TimeInterval) throws {
        let videoFileName = string(in: row, forKey: "video")
        let content = string(in: row, forKey: "des")
        guard !videoFileName.isEmpty, !content.isEmpty else { return }

        _ = try entryRepository.createSeedEntry(
            authorID: memberID,
            theme: string(in: row, forKey: "theme"),
            content: content,
            imageName: LocalVideoStore.entryImagePrefix + videoFileName,
            reactionCount: Int64.random(in: 50...500),
            replyCount: 0,
            createdAt: seedDate(sequence: sequence)
        )
    }

    private func seedImageEntry(from dynamic: [String: Any], memberID: UUID, sequence: TimeInterval) throws {
        let imageName = assetName(from: string(in: dynamic, forKey: "image"))
        let content = string(in: dynamic, forKey: "des")
        guard !imageName.isEmpty, !content.isEmpty else { return }

        _ = try entryRepository.createSeedEntry(
            authorID: memberID,
            theme: string(in: dynamic, forKey: "theme"),
            content: content,
            imageName: imageName,
            reactionCount: 124,
            replyCount: 0,
            createdAt: seedDate(sequence: sequence)
        )
    }

    private func seedDate(sequence: TimeInterval) -> Date {
        Date().addingTimeInterval(-sequence * 1_800)
    }

    private func string(in row: [String: Any], forKey key: String) -> String {
        (row[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private func replies(in row: [String: Any]) -> [String] {
        (row["commend"] as? [String])?.filter { !$0.isEmpty } ?? []
    }

    private func dynamics(in row: [String: Any]) -> [[String: Any]] {
        row["dy"] as? [[String: Any]] ?? []
    }

    private func assetName(from fileName: String) -> String {
        let trimmed = fileName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        return (trimmed as NSString).deletingPathExtension
    }

}
