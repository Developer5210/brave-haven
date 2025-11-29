package com.mybravehaven.app

import android.content.res.AssetManager
import java.io.File

object AssetCopier {
    private const val TAG = "AssetCopier"

    fun copyAssetsRecursively(assetManager: AssetManager, assetDir: String, outDir: File) {
        if (!outDir.exists()) outDir.mkdirs()

        val items = assetManager.list(assetDir) ?: emptyArray()

        if (items.isEmpty()) {
            assetManager.open(assetDir).use { input ->
                File(outDir.parentFile, outDir.name).outputStream().use { output ->
                    input.copyTo(output)
                }
            }
            return
        }

        for (name in items) {
            val childAssetPath = if (assetDir.isEmpty()) name else "$assetDir/$name"
            val childOut = File(outDir, name)
            val children = assetManager.list(childAssetPath) ?: emptyArray()

            if (children.isEmpty()) {
                assetManager.open(childAssetPath).use { input ->
                    childOut.outputStream().use { output ->
                        input.copyTo(output)
                    }
                }
            } else {
                copyAssetsRecursively(assetManager, childAssetPath, childOut)
            }
        }
    }
}