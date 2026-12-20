class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1040.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aos-darwin-arm64"
    sha256 "79546b17863ee34a174254fc913cdfe61241514bcb52e3f2d3332ce9bef89c03"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aoscompose-darwin-arm64"
      sha256 "79546b17863ee34a174254fc913cdfe61241514bcb52e3f2d3332ce9bef89c03"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aosguard-darwin-arm64"
      sha256 "a30a7929c562ed4ed864e5e3ec30d596a9e3dfb0fbcd89d1837780cce9f3656c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9b06b046d7f2ab0e0da5ff6674cd65f06d847d23f4bbbbdc494a29edfc6b12ef"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aos-linux-amd64"
      sha256 "638e4568220d5d6046195f7450370a9bf64d21eb8cd2acf603601a9a89a7c7cb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aoscompose-linux-amd64"
        sha256 "638e4568220d5d6046195f7450370a9bf64d21eb8cd2acf603601a9a89a7c7cb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aosguard-linux-amd64"
        sha256 "f5d16a4abdecf4835eb77a9c15c05060df52fdd309c6830b2eca686e2e4fb090"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/treehouse-linux-amd64"
        sha256 "f7ab0e5177f0a5814de6c5828a4976ceed8b27b92104f6c5662615988002f939"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aos-linux-arm64"
      sha256 "f1de228372e13bb6f3402cda20f9c62fd5b481a3a19f802a41cb2c82f733c221"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aoscompose-linux-arm64"
        sha256 "f1de228372e13bb6f3402cda20f9c62fd5b481a3a19f802a41cb2c82f733c221"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/aosguard-linux-arm64"
        sha256 "8e8002314b25292d254755691659adfa10da5cadb9f34daccf9febf8a1025527"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1040.0/treehouse-linux-arm64"
        sha256 "29ff08170675a5d99816e038af2fef8251d25ac9104c2918559db6a82c32a0da"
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
