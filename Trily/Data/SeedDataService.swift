import Foundation

@MainActor
final class SeedDataService {
    private enum Constants {
        static let didSeedKey = "didSeedTrilyEmbeddedDataV1"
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

    private struct SeedUser {
        let row: [String: Any]
        let user: UserRecord
    }

    private let userRepository: UserRepository
    private let postRepository: PostRepository
    private let commentRepository: CommentRepository
    private let messageRepository: MessageRepository
    private let defaults: UserDefaults

    init(
        userRepository: UserRepository,
        postRepository: PostRepository,
        commentRepository: CommentRepository,
        messageRepository: MessageRepository,
        defaults: UserDefaults = .standard
    ) {
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
        self.messageRepository = messageRepository
        self.defaults = defaults
    }

    func seedAppDataIfNeeded() throws {
        let seedUsers = try seedUsers(from: Self.seedRows)
        if try !postRepository.hasPosts() {
            try seedPosts(for: seedUsers)
        }
        try seedVideoCommentsIfNeeded(for: seedUsers)
        try seedImageCommentsIfNeeded(for: seedUsers)
    }

    func seedCurrentUserDataIfNeeded(currentUser: UserRecord) throws {
        _ = currentUser
    }

    private func seedUsers(from rows: [[String: Any]]) throws -> [SeedUser] {
        try rows.compactMap { row in
            let displayName = string(in: row, forKey: "name")
            guard !displayName.isEmpty else { return nil }

            let user = try userRepository.createSeedUser(
                account: "seed-\(displayName.lowercased())@trily.local",
                email: "\(displayName)@gmail.com",
                displayName: displayName,
                avatarName: assetName(from: string(in: row, forKey: "avatr")),
                bio: string(in: row, forKey: "bio")
            )
            return SeedUser(row: row, user: user)
        }
    }

    private func seedPosts(for seedUsers: [SeedUser]) throws {
        var sequence: TimeInterval = 0
        for seedUser in seedUsers {
            sequence += 1
            try seedVideoPost(from: seedUser.row, userID: seedUser.user.id, sequence: sequence)

            for dynamic in dynamics(in: seedUser.row) {
                sequence += 1
                try seedImagePost(from: dynamic, userID: seedUser.user.id, sequence: sequence)
            }
        }
    }

    private func seedVideoCommentsIfNeeded(for seedUsers: [SeedUser]) throws {
        guard !seedUsers.isEmpty else { return }

        for seedUser in seedUsers {
            let videoComments = comments(in: seedUser.row)
            guard !videoComments.isEmpty else { continue }

            let videoContent = string(in: seedUser.row, forKey: "des")
            let videoPost = try postRepository.fetchPosts(authorID: seedUser.user.id).first {
                $0.type == .video && $0.content == videoContent
            }
            guard let videoPost, try commentRepository.commentCount(postID: videoPost.id) == 0 else {
                continue
            }

            try seedComments(
                videoComments,
                post: videoPost,
                postAuthorID: seedUser.user.id,
                seedUsers: seedUsers
            )
        }
    }

    private func seedImageCommentsIfNeeded(for seedUsers: [SeedUser]) throws {
        guard !seedUsers.isEmpty else { return }

        for seedUser in seedUsers {
            for dynamic in dynamics(in: seedUser.row) {
                let dynamicComments = comments(in: dynamic)
                let content = string(in: dynamic, forKey: "des")
                guard !dynamicComments.isEmpty, !content.isEmpty else { continue }

                let post = try postRepository.fetchPosts(authorID: seedUser.user.id).first {
                    $0.type == .dynamic && $0.content == content
                }
                guard let post, try commentRepository.commentCount(postID: post.id) == 0 else {
                    continue
                }

                try seedComments(
                    dynamicComments,
                    post: post,
                    postAuthorID: seedUser.user.id,
                    seedUsers: seedUsers
                )
            }
        }
    }

    private func seedComments(
        _ comments: [String],
        post: PostRecord,
        postAuthorID: UUID,
        seedUsers: [SeedUser]
    ) throws {
        let commenters = seedUsers.map(\.user).filter { $0.id != postAuthorID }
        guard !commenters.isEmpty else { return }

        for (index, comment) in comments.enumerated() {
            guard let commenter = commenters.randomElement() else { continue }
            try commentRepository.createComment(
                postID: post.id,
                authorID: commenter.id,
                content: comment,
                createdAt: post.createdAt.addingTimeInterval(TimeInterval((index + 1) * 120))
            )
        }
    }

    private func seedRelations(for seedUsers: [SeedUser], currentUser: UserRecord) throws {
        guard !seedUsers.isEmpty else { return }

        for (index, seedUser) in seedUsers.enumerated() {
            let nextUser = seedUsers[(index + 1) % seedUsers.count].user
            let secondNextUser = seedUsers[(index + 2) % seedUsers.count].user
            try userRepository.createRelation(from: seedUser.user.id, to: nextUser.id, type: .follow)
            try userRepository.createRelation(from: seedUser.user.id, to: secondNextUser.id, type: .follow)
            try userRepository.createRelation(from: currentUser.id, to: seedUser.user.id, type: .follow)
        }

        if seedUsers.count > 2 {
            try userRepository.createRelation(from: currentUser.id, to: seedUsers[2].user.id, type: .block)
        }
    }

    private func seedMessagesWithMaya(for currentUser: UserRecord, seedUsers: [SeedUser]) throws {
        let maya = seedUsers.first { $0.user.displayName == "Maya" }
        let partner = maya?.user.id == currentUser.id
            ? seedUsers.first { $0.user.id != currentUser.id }?.user
            : maya?.user
        guard let partner else { return }

        let baseDate = seedDate(sequence: 80)
        let messages = [
            MessageRepository.SeedMessage(
                senderID: partner.id,
                receiverID: currentUser.id,
                text: "Hi! I saw your travel post and wanted to say hello.",
                isRead: false,
                createdAt: baseDate
            ),
            MessageRepository.SeedMessage(
                senderID: currentUser.id,
                receiverID: partner.id,
                text: "Thanks, \(partner.displayName). I'm glad you liked it.",
                isRead: true,
                createdAt: baseDate.addingTimeInterval(90)
            ),
            MessageRepository.SeedMessage(
                senderID: partner.id,
                receiverID: currentUser.id,
                text: "Your video is really wonderful.",
                isRead: false,
                createdAt: baseDate.addingTimeInterval(180)
            ),
            MessageRepository.SeedMessage(
                senderID: partner.id,
                receiverID: currentUser.id,
                text: "Let's share more travel stories soon.",
                isRead: false,
                createdAt: baseDate.addingTimeInterval(270)
            )
        ]
        try messageRepository.createSeedThread(
            participantAID: currentUser.id,
            participantBID: partner.id,
            messages: messages
        )
    }

    private func seedVideoPost(from row: [String: Any], userID: UUID, sequence: TimeInterval) throws {
        let videoFileName = string(in: row, forKey: "video")
        let content = string(in: row, forKey: "des")
        guard !videoFileName.isEmpty, !content.isEmpty else { return }

        _ = try postRepository.createSeedPost(
            authorID: userID,
            theme: string(in: row, forKey: "theme"),
            content: content,
            imageName: LocalVideoStore.postImagePrefix + videoFileName,
            likeCount: Int64.random(in: 50...500),
            commentCount: 0,
            createdAt: seedDate(sequence: sequence)
        )
    }

    private func seedImagePost(from dynamic: [String: Any], userID: UUID, sequence: TimeInterval) throws {
        let imageName = assetName(from: string(in: dynamic, forKey: "image"))
        let content = string(in: dynamic, forKey: "des")
        guard !imageName.isEmpty, !content.isEmpty else { return }

        _ = try postRepository.createSeedPost(
            authorID: userID,
            theme: string(in: dynamic, forKey: "theme"),
            content: content,
            imageName: imageName,
            likeCount: 124,
            commentCount: 0,
            createdAt: seedDate(sequence: sequence)
        )
    }

    private func seedDate(sequence: TimeInterval) -> Date {
        Date().addingTimeInterval(-sequence * 1_800)
    }

    private func string(in row: [String: Any], forKey key: String) -> String {
        (row[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private func comments(in row: [String: Any]) -> [String] {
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
