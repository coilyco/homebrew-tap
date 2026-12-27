class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1087.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aos-darwin-arm64"
    sha256 "ec42bd46a71ecd0324a4fddd0a4bfd870b036522707e11cbc9f13b86d007c25f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aoscompose-darwin-arm64"
      sha256 "ec42bd46a71ecd0324a4fddd0a4bfd870b036522707e11cbc9f13b86d007c25f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aosguard-darwin-arm64"
      sha256 "42f4fce31b182000ea76372a4bc995c052912bbde3fbc23bd0b4f42d411e6fa7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f7a8bf36326a3a3fa89c135cdb260e494b55ba877aceb21ce04f81499af38788"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aos-linux-amd64"
      sha256 "4e365c67139913de67c85ee1d94435cdc6e07dae73aa343064a5bee42fb6fff8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aoscompose-linux-amd64"
        sha256 "4e365c67139913de67c85ee1d94435cdc6e07dae73aa343064a5bee42fb6fff8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/aosguard-linux-amd64"
        sha256 "874f3840859914961d7020193020f0779effd11e9b663bc4e680d8682c8203a8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1087.0/treehouse-linux-amd64"
        sha256 "3d5aedbf1fe36f0f53892970c9252f418e8dfa40ffdc9e94d4a8bd98e1be4284"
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
