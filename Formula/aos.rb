class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.820.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aos-darwin-arm64"
    sha256 "22dfb623291b9145c1789c17bca3ce66b5ac404bf14c21792422418a72dd32ed"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aoscompose-darwin-arm64"
      sha256 "22dfb623291b9145c1789c17bca3ce66b5ac404bf14c21792422418a72dd32ed"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aosguard-darwin-arm64"
      sha256 "778139188c523f2c54d97b59dea8660b5044fda3e6776f861907115343d74642"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c86122a2cb457c34874e3a2190cbe1f61f4b11355c1f5de5f96a08deb2d2b1e7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aos-linux-amd64"
      sha256 "f3904efa822592442508c87539ba62bc055995523c04c79d9513cf149cea2903"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aoscompose-linux-amd64"
        sha256 "f3904efa822592442508c87539ba62bc055995523c04c79d9513cf149cea2903"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aosguard-linux-amd64"
        sha256 "555f5c694b9d2e555874be7e7eee89bbbe2e758afa27b79c7bc639333d2e5d28"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/treehouse-linux-amd64"
        sha256 "cc6be959639c6aa50ae04cd70a27c3fe305cc8d95a0b2acc521ec9dfb5762357"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aos-linux-arm64"
      sha256 "505a8ea266fd27fcfcd0162fed405f3a8d488b98f0e6755b5f117374b5f376d4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aoscompose-linux-arm64"
        sha256 "505a8ea266fd27fcfcd0162fed405f3a8d488b98f0e6755b5f117374b5f376d4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/aosguard-linux-arm64"
        sha256 "d86075adedc5312ab3078f11fec8083426d3195f4074b2b49357a27051c4d010"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.820.0/treehouse-linux-arm64"
        sha256 "ab000143214e0121a89facc103904084f9d038be6a174bbd761f9b3177e85684"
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
