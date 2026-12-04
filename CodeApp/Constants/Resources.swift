//
//  Resources.swift
//  Code
//
//  Created by Ken Chung on 7/11/2022.
//

import Foundation

class Resources {
    private static var sharedLibraryDirectoryOverride: URL?

    static func configureSharedLibraryDirectory(_ directory: URL) {
        sharedLibraryDirectoryOverride = directory
    }

    static func sharedLibraryDirectory() throws -> URL {
        let fileManager = FileManager.default
        let directory: URL

        if let sharedLibraryDirectoryOverride {
            directory = sharedLibraryDirectoryOverride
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

    static let clangLib = URL(fileURLWithPath: Bundle.main.resourcePath!).appendingPathComponent(
        "ClangLib")

    static let wasmHTML = URL(
        fileURLWithPath: Bundle.main.path(
            forResource: "wasm-worker", ofType: "html", inDirectory: "ClangLib")!)

    static let themes = URL(fileURLWithPath: Bundle.main.resourcePath!).appendingPathComponent(
        "Themes")

    static let pythonLibrary = URL(fileURLWithPath: Bundle.main.resourcePath!)
        .appendingPathComponent(
            "Library")

    static let carcert = Bundle.main.url(forResource: "cacert", withExtension: "pem")!

    static let npm = Bundle.main.url(forResource: "npm", withExtension: "bundle")!
}
