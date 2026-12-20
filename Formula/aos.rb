class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1053.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aos-darwin-arm64"
    sha256 "625943d454387a1bde09e82a87a238c54a2e9ea5967fe7874095eba4ce16585e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aoscompose-darwin-arm64"
      sha256 "625943d454387a1bde09e82a87a238c54a2e9ea5967fe7874095eba4ce16585e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aosguard-darwin-arm64"
      sha256 "0b152c3bd73d4938b80ec07db4529626d9543aa9bbcca9abfe37f12f77693b02"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "efa4b26df7dfe98cc1a0c96dca4b734d2eebad5fd1e5463780c48bfadaad911d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aos-linux-amd64"
      sha256 "f70405697dabd8b401681e477b81741b6a67a4db9b3b41f29f9ead6441fdbe06"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aoscompose-linux-amd64"
        sha256 "f70405697dabd8b401681e477b81741b6a67a4db9b3b41f29f9ead6441fdbe06"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aosguard-linux-amd64"
        sha256 "75a72c99773df00efe832c535a88d3bcc8f271091d4e5ee719948a99a15c6666"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/treehouse-linux-amd64"
        sha256 "eafa93b00b4522c4185ed5d8e0121b278a2252eb4e1a94f8717fc0637db200fb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aos-linux-arm64"
      sha256 "4e80a21d5d6485d05209269f31f4f4fab56e946e15468687501ee2953787fbb2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aoscompose-linux-arm64"
        sha256 "4e80a21d5d6485d05209269f31f4f4fab56e946e15468687501ee2953787fbb2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/aosguard-linux-arm64"
        sha256 "922ff84720cf03b7ba1c669039fecc18643edb6d763e09452d7a52ad0eaa7db3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1053.0/treehouse-linux-arm64"
        sha256 "13dc2bf9b73814817a4551afd3345c6cbd9f91e0f95351dcb2403e2c2ed73531"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
