class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.880.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aos-darwin-arm64"
    sha256 "2eaa33436afa4ec074f43ef350b530606e0c274d4eb6700357714a065bc8244a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aoscompose-darwin-arm64"
      sha256 "2eaa33436afa4ec074f43ef350b530606e0c274d4eb6700357714a065bc8244a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aosguard-darwin-arm64"
      sha256 "9627ca4bd1ff114af5ee3906b53d83e5d2effd359396eac821816b9b93c9dcae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "be8ae8168d6dd02a07b632e3064638931579c9b86286c5cadd825a220dee9254"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aos-linux-amd64"
      sha256 "93b0d40456bc449829e9a802893837362682658145497c4a59b74bc5e367dc16"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aoscompose-linux-amd64"
        sha256 "93b0d40456bc449829e9a802893837362682658145497c4a59b74bc5e367dc16"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aosguard-linux-amd64"
        sha256 "bba4968ba813427d09633c19b10c62ca9d5c6c4831eea5e95d78913d4b38be1b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/treehouse-linux-amd64"
        sha256 "93cc49c287265f8c763bc14738a0dcfe7a6712cc365696c4ba31fa0e2f4fe0fd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aos-linux-arm64"
      sha256 "fbf239ee35615b4823d7a5b6c2f196831a14314015d4c2f50931099bd955ce1b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aoscompose-linux-arm64"
        sha256 "fbf239ee35615b4823d7a5b6c2f196831a14314015d4c2f50931099bd955ce1b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/aosguard-linux-arm64"
        sha256 "7d73078176826bbdb9a31dcde465a147c57021d3cb0e7a540a6226418a7fca72"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.880.0/treehouse-linux-arm64"
        sha256 "11e295fcb610298b7e75c416221f8ae91ce88bba8c3664d0781cbcd164782f9e"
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
