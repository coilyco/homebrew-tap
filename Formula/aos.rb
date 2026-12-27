class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1096.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aos-darwin-arm64"
    sha256 "a4fc2afc94c9bcac14bb4600dce69e766a80a997767450d0c70bdea2f383d7e0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aoscompose-darwin-arm64"
      sha256 "a4fc2afc94c9bcac14bb4600dce69e766a80a997767450d0c70bdea2f383d7e0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aosguard-darwin-arm64"
      sha256 "95c16e12ce7c5f3384a73b3c74ed5b4c84f7056c058a8e728f2e581da3119305"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "17b35af26dbec3c35e5991cc55f02262784622eec5c4292c8104d0e2a12ecbc3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aos-linux-amd64"
      sha256 "011d6f4b34fda75d47b21f75de4739aaa236ed8f8f8239aea510e1674c89661a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aoscompose-linux-amd64"
        sha256 "011d6f4b34fda75d47b21f75de4739aaa236ed8f8f8239aea510e1674c89661a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/aosguard-linux-amd64"
        sha256 "cf6b7b834c3afdc689994a362be0ba89e75116ab8c86d07417223dfa3fd7c470"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1096.0/treehouse-linux-amd64"
        sha256 "802a921f5d7b360825d23c6cc2b419878e5f8ebb73b4d537ac09ed9b33499817"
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
