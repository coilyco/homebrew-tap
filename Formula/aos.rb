class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.872.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aos-darwin-arm64"
    sha256 "ffcc80e248c5aba51c6029e40badf2b3ce6d36a4c90850495947a87222a27927"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aoscompose-darwin-arm64"
      sha256 "ffcc80e248c5aba51c6029e40badf2b3ce6d36a4c90850495947a87222a27927"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aosguard-darwin-arm64"
      sha256 "33de5dfc455c302ceb5dbf9f3d8718df4372c2c610e1e8761501dd9e197f9c8b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f862fb3cbe0ab651c61a0429031a0985a8cb4b0d0a4984f5e0117c37a80eced2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aos-linux-amd64"
      sha256 "f2e4a82f80641ead6583010a83e80901981e69b69b2f172083e4213179e3fb01"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aoscompose-linux-amd64"
        sha256 "f2e4a82f80641ead6583010a83e80901981e69b69b2f172083e4213179e3fb01"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aosguard-linux-amd64"
        sha256 "5635e0e8a09062015780575d8614dd1ef4420d2b352187000debb91f7b96c06a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/treehouse-linux-amd64"
        sha256 "c91177c42f1eb1362e5d5d240b64eb8c75d7e6e5f030ed9088ab96f53aafd08c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aos-linux-arm64"
      sha256 "6fc02e4a60f530bf3dfbcce7e2354da6d8eb9a15f01e6ae9327c82856d127733"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aoscompose-linux-arm64"
        sha256 "6fc02e4a60f530bf3dfbcce7e2354da6d8eb9a15f01e6ae9327c82856d127733"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/aosguard-linux-arm64"
        sha256 "a11c4a579128d41581aa86d6b10beab76597d2d78a83a3d550f0bec79b1ab937"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.872.0/treehouse-linux-arm64"
        sha256 "4e8943225d4205eb1b136aa6e3f93c6c4985fc0164c398a51df9375a2ea69e59"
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
