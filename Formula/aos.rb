class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1136.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aos-darwin-arm64"
    sha256 "30893e74942936e2621a11d2118488c1e3232385c99685b080f891f7f90fe7a3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aoscompose-darwin-arm64"
      sha256 "30893e74942936e2621a11d2118488c1e3232385c99685b080f891f7f90fe7a3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aosguard-darwin-arm64"
      sha256 "c8f02463ff117e0d3240995adcd92aa74c94457c8bf5bd0e99256f8a12c3edb8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a270c73ba12e0b821451a9bb3f9f93557e2970828d5f758b0da422acfd4d4eae"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aos-linux-amd64"
      sha256 "dbb395cbf2891cee016f5ba944b83a1ad70b9ce9242b544d24388d9b32388413"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aoscompose-linux-amd64"
        sha256 "dbb395cbf2891cee016f5ba944b83a1ad70b9ce9242b544d24388d9b32388413"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aosguard-linux-amd64"
        sha256 "ba9ff35164f36850fcd5d90bcc792d9f49c58822ba62f9cba60717cb89d7f9fd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/treehouse-linux-amd64"
        sha256 "f859f605cf01a5a26d2f25dcc87b9e522500b1cf890353da1efdffa9098b116c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aos-linux-arm64"
      sha256 "65c5ef36f9831a89c5cf074e1728856177d36e8f125394625aaf624b514b9106"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aoscompose-linux-arm64"
        sha256 "65c5ef36f9831a89c5cf074e1728856177d36e8f125394625aaf624b514b9106"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/aosguard-linux-arm64"
        sha256 "89608c3a5efbaeb0c5c9464c790609bcd43cb0f0dbfbb1ea091d1595ddc3f3a2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1136.0/treehouse-linux-arm64"
        sha256 "8110f77fa5ae5e9c53f96806ec90873083a566601b4a0c113fd0383256c7c252"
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
