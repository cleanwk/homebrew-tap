class Openmenu < Formula
  desc "Search and copy personal prompts and bookmarks from the menu bar"
  homepage "https://github.com/cleanwk/openMenu"
  url "https://github.com/cleanwk/openMenu/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "3bdbb11305fa61e345b3f8cb876af80744b05baa2612be8435795b66a079ffc3"
  version "1.1.1"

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
