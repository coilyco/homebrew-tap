class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1144.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aos-darwin-arm64"
    sha256 "9170a581094a2690071c6e5064495ac8b23f913590d28d4b8dfa09403e2b8c67"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aoscompose-darwin-arm64"
      sha256 "9170a581094a2690071c6e5064495ac8b23f913590d28d4b8dfa09403e2b8c67"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aosguard-darwin-arm64"
      sha256 "e65ef8b54915ad07cbd0a1114b885c3e4236e7ed4c0e65df7f8e691c6aa4a7bd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "253c73cc96e106d6535781ff164cb7e3ec013f8796146386cf3e1442433cdc37"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aos-linux-amd64"
      sha256 "7423aa23306e8c4830128899e0899949dae429b317b5905337ac409f3fa61f28"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aoscompose-linux-amd64"
        sha256 "7423aa23306e8c4830128899e0899949dae429b317b5905337ac409f3fa61f28"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aosguard-linux-amd64"
        sha256 "85fb9d0b29dd8500dfb7e73b595e9b438cf86dc5b9f6390a3d807005976a6a00"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/treehouse-linux-amd64"
        sha256 "cd46190547b77a54ef3304b72d306b2a260e6c6214a80b699ff9886b532b8dc8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aos-linux-arm64"
      sha256 "8ecc783504a7ab70ca2867bd4dd06c99808d2bda1bc5c08ee7124e0237761c78"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aoscompose-linux-arm64"
        sha256 "8ecc783504a7ab70ca2867bd4dd06c99808d2bda1bc5c08ee7124e0237761c78"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/aosguard-linux-arm64"
        sha256 "3f6fbc7bd60276c952980d6e758e0628bc51d2b9033194dc1e8fd707c6cf1398"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1144.0/treehouse-linux-arm64"
        sha256 "f1df053af85db0ccc1b5e8dafdb57854201bd6232e322c9fb5bb00a995a10cb3"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
