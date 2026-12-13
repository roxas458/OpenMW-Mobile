// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <cstdlib>
#include <filesystem>
#include <mach-o/dyld.h>
#include <stdexcept>
#include <string>
#include <vector>

namespace Files
{
    // iOS uses a flat app bundle and per-app writable sandbox. Never search
    // desktop Wine prefixes or write to the signed application bundle.
    struct IOSPath
    {
        explicit IOSPath(const std::string&) {}
        static std::filesystem::path home()
        {
            const char* value = std::getenv("HOME");
            if (!value || !*value || !std::filesystem::path(value).is_absolute())
                throw std::runtime_error("iOS sandbox HOME is unavailable");
            return value;
        }
        static std::filesystem::path bundle()
        {
            uint32_t size = 0;
            _NSGetExecutablePath(nullptr, &size);
            if (!size) throw std::runtime_error("iOS executable path unavailable");
            std::vector<char> buf(size);
            if (_NSGetExecutablePath(buf.data(), &size) != 0)
                throw std::runtime_error("iOS executable path lookup failed");
            return std::filesystem::path(buf.data()).parent_path();
        }
        std::filesystem::path getUserConfigPath() const { return home() / "Library/Application Support/OpenMW-Mobile/config"; }
        std::filesystem::path getUserDataPath() const { return home() / "Library/Application Support/OpenMW-Mobile/data"; }
        std::filesystem::path getGlobalConfigPath() const { return bundle(); }
        std::filesystem::path getLocalPath() const { return bundle(); }
        std::filesystem::path getGlobalDataPath() const { return bundle(); }
        std::filesystem::path getCachePath() const { return home() / "Library/Caches/OpenMW-Mobile"; }
        std::vector<std::filesystem::path> getInstallPaths() const { return {home() / "Documents/Data Files"}; }
    };
}
