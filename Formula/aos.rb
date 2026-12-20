class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.986.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aos-darwin-arm64"
    sha256 "64fcd2ddcb0aaf15765202489dd098f13953178a4ed22c50fb33f0558886c2cc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aoscompose-darwin-arm64"
      sha256 "64fcd2ddcb0aaf15765202489dd098f13953178a4ed22c50fb33f0558886c2cc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aosguard-darwin-arm64"
      sha256 "25c2d2d937ef3f0a3177c0e93440fcb733d58e1f44b65cd35876621c1e9beff5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0e9b3208d0627bf8498d4a34b64bdf6cdf151e945bd2bbcde353794f02f55174"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aos-linux-amd64"
      sha256 "a8ae7fff3e1fc9c00f5147268c6ffa1e540804a490dbd60af49a2835239d8bfb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aoscompose-linux-amd64"
        sha256 "a8ae7fff3e1fc9c00f5147268c6ffa1e540804a490dbd60af49a2835239d8bfb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aosguard-linux-amd64"
        sha256 "da22b4dd5fa5498d43126b02b9bc168ed710553b0aab2a4e33f92a099ec43413"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/treehouse-linux-amd64"
        sha256 "f8bc062e0cb3b271c541802433f6e60f1b6092131133af83c5d032d060bd4105"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aos-linux-arm64"
      sha256 "302d295e5975e75f118f63593d44dedfada4dc1683200df063d6645f348f4cc8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aoscompose-linux-arm64"
        sha256 "302d295e5975e75f118f63593d44dedfada4dc1683200df063d6645f348f4cc8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/aosguard-linux-arm64"
        sha256 "47f5f180708cbd484d62ce1ec3022340158f0f008693226e707a85be0b0feb0d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.986.0/treehouse-linux-arm64"
        sha256 "26d10e330b1f66d9737829a618d2febc45d42e16b7010ea4c52056461580e6ae"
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
