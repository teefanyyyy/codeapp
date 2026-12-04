//
//  ExtensionCommunicationHelper.swift
//  Code
//
//  Created by Ken Chung on 29/04/2024.
//

import Foundation

enum SharedLibraryDirectory {
    private static var configuredURL: URL?

    static func configure(_ url: URL) {
        configuredURL = url
    }

    static func url() throws -> URL {
        let fileManager = FileManager.default
        let directory: URL
        if let configuredURL {
            directory = configuredURL
        } else {
            directory = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("CodeApp", isDirectory: true)
        }

        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }
}

class ExtensionCommunicationHelper {
    static func writeToStdin(data: String) {
        write(data: data, fileName: "stdin", notification: "com.thebaselab.code.node.stdin")
    }

    static func writeToStdout(data: String) {
        write(data: data, fileName: "stdout", notification: "com.thebaselab.code.node.stdout")
    }

    private static func write(data: String, fileName: String, notification: String) {
        let sharedURL: URL
        do {
            sharedURL = try SharedLibraryDirectory.url()
        } catch {
            print("Unable to access the shared library directory: \(error)")
            return
        }

        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordinationError: NSError?
        coordinator.coordinate(
            writingItemAt: sharedURL.appendingPathComponent(fileName),
            options: .forReplacing,
            error: &coordinationError,
            byAccessor: { url in
                do {
                    try data.write(to: url, atomically: true, encoding: .utf8)
                } catch {
                    print("Unable to write extension communication data: \(error)")
                    return
                }

                let notificationName = CFNotificationName(notification as CFString)
                let notificationCenter = CFNotificationCenterGetDarwinNotifyCenter()
                CFNotificationCenterPostNotification(
                    notificationCenter, notificationName, nil, nil, false)
            })
        if let coordinationError {
            print("Unable to coordinate extension communication data: \(coordinationError)")
        }
    }
}
