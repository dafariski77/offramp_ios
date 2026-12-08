import SafariServices

final class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        guard let item = context.inputItems.first as? NSExtensionItem,
              let message = item.userInfo?[SFExtensionMessageKey] as? [String: Any],
              (message["type"] as? String) == "sessionEnd" else {
            context.completeRequest(returningItems: nil)
            return
        }

        let host = (message["host"] as? String) ?? "safari.web"
        let clips = (message["clipsCount"] as? Int) ?? 0
        let startMs = (message["startedAt"] as? Double) ?? 0
        let endMs = (message["endedAt"] as? Double) ?? 0

        if endMs > startMs {
            let record = PendingSessionRecord(
                id: UUID(),
                bundleID: host,
                appDisplayName: "\(host) (Safari)",
                startedAt: Date(timeIntervalSince1970: startMs / 1000.0),
                endedAt: Date(timeIntervalSince1970: endMs / 1000.0),
                sourceRaw: "safariWeb",
                clipsCount: clips,
                intentTag: nil
            )
            LaunchPassStore().enqueuePendingSession(record)
        }
        context.completeRequest(returningItems: nil)
    }
}
