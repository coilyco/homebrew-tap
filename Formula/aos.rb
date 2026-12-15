class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.946.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aos-darwin-arm64"
    sha256 "6b7d4c8dcd1126362e022757259ef58e560bfa6725943e53facb37f936c5affe"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aoscompose-darwin-arm64"
      sha256 "6b7d4c8dcd1126362e022757259ef58e560bfa6725943e53facb37f936c5affe"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aosguard-darwin-arm64"
      sha256 "671ce9920f3df39e4043a60842df162b61f5a48d2be46b32b8d18a02112f3e19"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2bec241f526073e0286edd0e461acd49dfe4ad49d239c474b3702a6e717a39a9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aos-linux-amd64"
      sha256 "0bae34c7385af3c3dc3e5fe4b4f28537b469e5f3ec9c8d5e752ce5d3a975b9c4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aoscompose-linux-amd64"
        sha256 "0bae34c7385af3c3dc3e5fe4b4f28537b469e5f3ec9c8d5e752ce5d3a975b9c4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aosguard-linux-amd64"
        sha256 "18caf1b6d7ff742eb22f36b48216061d2c67b6856622971108626ed7446f6bcb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/treehouse-linux-amd64"
        sha256 "770334f2d0ce655d321f043d0d5b1c14b01a89b002979135e110d117ca478be5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aos-linux-arm64"
      sha256 "ce0885e3a6efd92eb5c997d9327009390ba7a7cdccdd20403b76a8c87b1e3cc3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aoscompose-linux-arm64"
        sha256 "ce0885e3a6efd92eb5c997d9327009390ba7a7cdccdd20403b76a8c87b1e3cc3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/aosguard-linux-arm64"
        sha256 "cc6333598b8841d505b9f0a96164a028417fc80242c8bf59698394f66e3a2086"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.946.0/treehouse-linux-arm64"
        sha256 "c92c83f890580f967b8fd92788a08fab3d6cc6742fda6197f65d3da46d5576ba"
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
