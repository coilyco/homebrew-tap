class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.764.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aos-darwin-arm64"
    sha256 "5b49c9985d8fa4d62e932123104e288c97d92f25e2e0f45fa4105b107c8384d8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aoscompose-darwin-arm64"
      sha256 "5b49c9985d8fa4d62e932123104e288c97d92f25e2e0f45fa4105b107c8384d8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aosguard-darwin-arm64"
      sha256 "31aad18e2495a5c75c5c185043cd241f0c14ce68ffc6c918f5ec7528c53c387a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "93781599dc3bc0344a36f927bf21ddad34acccb4d5ae8a61b81375d65de41fb0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aos-linux-amd64"
      sha256 "0fec5dd17ba7090f49371dde81b43074733224eb34b0b3c0f24c6e6faf7b07e5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aoscompose-linux-amd64"
        sha256 "0fec5dd17ba7090f49371dde81b43074733224eb34b0b3c0f24c6e6faf7b07e5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aosguard-linux-amd64"
        sha256 "8933a5ce73abf0dfeb5232becd67c61109ba8cd50eec895aad1dceab65087920"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/treehouse-linux-amd64"
        sha256 "bec9d14f5766970fd7a9834bc5567a83e9f83c13b4e44d8f29ea7a006bc4eb40"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aos-linux-arm64"
      sha256 "4e578fcecc0a8dd75ad8852e39384e1a6bd8d5012985c29b94983f54211a1747"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aoscompose-linux-arm64"
        sha256 "4e578fcecc0a8dd75ad8852e39384e1a6bd8d5012985c29b94983f54211a1747"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/aosguard-linux-arm64"
        sha256 "46fa11a91b6c02942b5e14b4cad9f9d5b97c81edeca8fb47c3df72a5d812b29d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.764.0/treehouse-linux-arm64"
        sha256 "2997cc73666a6e3014f86a970565f9440bd3b7309caf11f361fe939e74b77658"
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
