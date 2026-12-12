class Openmenu < Formula
  desc "Search and copy personal prompts and bookmarks from the menu bar"
  homepage "https://github.com/cleanwk/openMenu"
  url "https://github.com/cleanwk/openMenu/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "6145166d867820b388220b2df6c18ac46ab8e53579b9ac86953720518dcb8c81"
  version "1.4.0"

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
    (bin/"om").write <<~SH
      #!/bin/bash
      exec "#{opt_prefix}/OpenMenu.app/Contents/MacOS/OpenMenu" --cli "$@"
    SH
    (bin/"openmenu").write <<~SH
      #!/bin/bash
      if [[ "$1" == "--launcher" ]]; then
        exec "#{opt_prefix}/OpenMenu.app/Contents/MacOS/OpenMenu" "$@"
      fi
      exec /usr/bin/open "#{opt_prefix}/OpenMenu.app"
    SH
  end

  test do
    system "/usr/bin/codesign", "--verify", "--strict", prefix/"OpenMenu.app"
    assert_match 'om organize', shell_output("#{bin}/om --help")
    assert_match '"revision"', shell_output("#{bin}/om list")
    %w[alfred raycast].each do |launcher|
      assert_match '"items"', shell_output("#{bin}/openmenu --launcher #{launcher}")
    end
    assert_predicate prefix/"OpenMenu.app/Contents/MacOS/OpenMenu", :executable?
    assert_predicate prefix/"OpenMenu.app/Contents/Resources/OpenMenu.icns", :file?
    %w[en ja zh-Hans zh-Hant].each do |locale|
      assert_predicate prefix/"OpenMenu.app/Contents/Resources/#{locale}.lproj/Localizable.strings", :file?
    end
  end
end
