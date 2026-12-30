class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1177.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aos-darwin-arm64"
    sha256 "ae7ef82ff9c17fcb1a3955103757d46b4c528b458e93826a3d2fc16db03f70cc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aoscompose-darwin-arm64"
      sha256 "ae7ef82ff9c17fcb1a3955103757d46b4c528b458e93826a3d2fc16db03f70cc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aosguard-darwin-arm64"
      sha256 "9126a0ecf308d561ddbf674a3b9e70f0028268e4be62141295b4887ebfe78b2a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1b93e9b689b05a68b078e8d19b0316677e86ebc0aa495ceadedc7246dfb27e34"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aos-linux-amd64"
      sha256 "3ac83180768021876a4ea3be9cc74278bfdba0500bf41ef9ec7ef6002acb572e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aoscompose-linux-amd64"
        sha256 "3ac83180768021876a4ea3be9cc74278bfdba0500bf41ef9ec7ef6002acb572e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aosguard-linux-amd64"
        sha256 "c6472db11ce521b3ae9a8392d4c13af448e90c01204fdb0d548dd9361703c81e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/treehouse-linux-amd64"
        sha256 "96de2471c2e323668f01fa57f725cee5f7acdb0d6cd924c8b2ecc6d207ad0aca"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aos-linux-arm64"
      sha256 "a68e388858e324b7c5123f21fa77c019bc6f6879ec4edf8700178b178cd03aa4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aoscompose-linux-arm64"
        sha256 "a68e388858e324b7c5123f21fa77c019bc6f6879ec4edf8700178b178cd03aa4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/aosguard-linux-arm64"
        sha256 "f25b8963251c7abc0843ac20af6db8fa190444bc8b3025eb2584dcb2f8048b45"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1177.0/treehouse-linux-arm64"
        sha256 "3f36560e1239b2c7dfc7b6115ed4ca34e8a5fc90e6ebbe7c1f31c09da8a5b691"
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
