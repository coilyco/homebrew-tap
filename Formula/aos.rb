class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1088.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aos-darwin-arm64"
    sha256 "bea1daa4f68182fd7c2ee5e2a022d7dc58cd3b32711db80cf08d0e8167362708"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aoscompose-darwin-arm64"
      sha256 "bea1daa4f68182fd7c2ee5e2a022d7dc58cd3b32711db80cf08d0e8167362708"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aosguard-darwin-arm64"
      sha256 "3e518ec486e1ba3a5ff308711d0e40c7ce26bfc6920c22783f952778b2df4350"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ed573e5de88c5d513670c837f7d3b39d9cf89edecb64b6a7ca599417bf114aea"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aos-linux-amd64"
      sha256 "4e493fe588b5440eb42de60278ed8ee5840326b29312c52cc1dcf6e0d89b9453"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aoscompose-linux-amd64"
        sha256 "4e493fe588b5440eb42de60278ed8ee5840326b29312c52cc1dcf6e0d89b9453"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/aosguard-linux-amd64"
        sha256 "ecfaa52542a3a13fe183e09d4581fbeb446ccd22d68ba842717742ac7c58826a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1088.0/treehouse-linux-amd64"
        sha256 "09bfe9a8c3bfdb4156a3030652d5be3e3ace247ec377c8f2da5ee5966aaee894"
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
