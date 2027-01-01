class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1193.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aos-darwin-arm64"
    sha256 "58e994f10e6bb58046a8efcd536d369e326946626fd0e04d77bb66480a43d30f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aoscompose-darwin-arm64"
      sha256 "58e994f10e6bb58046a8efcd536d369e326946626fd0e04d77bb66480a43d30f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aosguard-darwin-arm64"
      sha256 "4c1517c49e1d63245a8ef75c3d6a9753ab6b9f9088fffaa2fd24835a43fac8f9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "844485bc241a9716d27496aa15dc62fba3a7c6fbbd15bc5d576ec5a749b6a6d5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aos-linux-amd64"
      sha256 "5dfd3c82ce5757e70adb49a242b8a0f6b383ba9a1a1f3329d6634c8e8352c0b3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aoscompose-linux-amd64"
        sha256 "5dfd3c82ce5757e70adb49a242b8a0f6b383ba9a1a1f3329d6634c8e8352c0b3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aosguard-linux-amd64"
        sha256 "a2daf943264ddbca80d0776efb441235a8040deed088a649e4e08c2312a386fc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/treehouse-linux-amd64"
        sha256 "607495abc84836734f819c29b0ecadab3a0a7370d704d0e33c1ae5135826a1af"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aos-linux-arm64"
      sha256 "94c8fbb5325170ff922f431b7d7aaab30d17733930992b4b309c59c9cba4fa2d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aoscompose-linux-arm64"
        sha256 "94c8fbb5325170ff922f431b7d7aaab30d17733930992b4b309c59c9cba4fa2d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/aosguard-linux-arm64"
        sha256 "dbaee7062ef017e39f8654af5e47fef172410474d2ce798ba4fcf77a038b7fa8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1193.0/treehouse-linux-arm64"
        sha256 "6e15365eef80f9be4b6f0fd155f063499ea12505ba581ba7d5cab79baca3f8de"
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
