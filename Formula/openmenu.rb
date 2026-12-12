class Openmenu < Formula
  desc "Search and copy personal prompts and bookmarks from the menu bar"
  homepage "https://github.com/cleanwk/openMenu"
  url "https://github.com/cleanwk/openMenu/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "ff605f3fc381997051af295ba5eb486afd644eb5685c96cd7fe91b4b785a83ce"
  version "1.2.0"

  depends_on xcode: ["16.0", :build]
  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    ENV["MACOSX_DEPLOYMENT_TARGET"] = "15.0"
    # SwiftUI macros already execute inside the Homebrew build sandbox.
    # Running a nested sandbox-exec fails on macOS 27.
    inreplace "scripts/build.sh", "xcrun swiftc -O", "xcrun swiftc -Xfrontend -disable-sandbox -O"
    system "/bin/bash", "scripts/build.sh", "--formula"
    prefix.install "dist/OpenMenu.app"
    (bin/"openmenu").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/OpenMenu.app"
    SH
  end

  test do
    system "/usr/bin/codesign", "--verify", "--strict", prefix/"OpenMenu.app"
    assert_predicate prefix/"OpenMenu.app/Contents/MacOS/OpenMenu", :executable?
    assert_predicate prefix/"OpenMenu.app/Contents/Resources/OpenMenu.icns", :file?
    %w[en ja zh-Hans zh-Hant].each do |locale|
      assert_predicate prefix/"OpenMenu.app/Contents/Resources/#{locale}.lproj/Localizable.strings", :file?
    end
  end
end
