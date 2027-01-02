class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1214.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aos-darwin-arm64"
    sha256 "2ec6e9402d1c0bc4dae4180db8fa8c2850821f67f5d6e5d54fbbf5b1dd79d6ab"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aoscompose-darwin-arm64"
      sha256 "2ec6e9402d1c0bc4dae4180db8fa8c2850821f67f5d6e5d54fbbf5b1dd79d6ab"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aosguard-darwin-arm64"
      sha256 "1a01b8e3bd1a839f3e9feb6d3f9f141869ca9920c2be1e375762038f0143ca73"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cd867403249acd2b0dda67e42dc9eb00e24d09a332bc32984c780b223e15375c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aos-linux-amd64"
      sha256 "a57cb65ba6fb8a4f8dcdd7cafc53cf07df07ac898747b0cc9b65bc2c1aab6a3a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aoscompose-linux-amd64"
        sha256 "a57cb65ba6fb8a4f8dcdd7cafc53cf07df07ac898747b0cc9b65bc2c1aab6a3a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aosguard-linux-amd64"
        sha256 "0f3a8b5ed6c865c4c92ccb64c2d248056c3e5c6eb82268cc8a5b03a24c4efa88"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/treehouse-linux-amd64"
        sha256 "83d89b5a9c09753de124bc0be6c90a40f70a11d7e0483185f6cf75707f154e3b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aos-linux-arm64"
      sha256 "328bb66440a17ce8538e2e7bbc60a5eb584d7c72acfc407dc59f49dfd1fec628"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aoscompose-linux-arm64"
        sha256 "328bb66440a17ce8538e2e7bbc60a5eb584d7c72acfc407dc59f49dfd1fec628"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/aosguard-linux-arm64"
        sha256 "de8f49109a5a12c0ddbe4d837717b0289f5340248dc09d6d95bc2e81e4cb885d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1214.0/treehouse-linux-arm64"
        sha256 "defbf45fe2532f38d031bccdb256c591f58e2135553878da14014c89c2680b6f"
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
