class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.914.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aos-darwin-arm64"
    sha256 "2815732ccaf1a7df807a41d9880e220a2eb70337891391271b20daa989b4f6d6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aoscompose-darwin-arm64"
      sha256 "2815732ccaf1a7df807a41d9880e220a2eb70337891391271b20daa989b4f6d6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aosguard-darwin-arm64"
      sha256 "73209cf0281110bc328dbb4b69ea7f53dff4b71df13dafd7e3ba0b48eadf8bb4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b6bb5a4ab1e5c11f85c65ee3198dc1494c9790d89d019902e23459a6d31f8cff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aos-linux-amd64"
      sha256 "b3d1f5c40a91a4776b51ee7c5b20ee9bcbcc285ced34b274291f7f92f8ca48bb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aoscompose-linux-amd64"
        sha256 "b3d1f5c40a91a4776b51ee7c5b20ee9bcbcc285ced34b274291f7f92f8ca48bb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aosguard-linux-amd64"
        sha256 "cf7aaf33066d815f37e2a41b8052e61fcdefa5e33311223a6778645448f1c695"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/treehouse-linux-amd64"
        sha256 "29723d768a08a759e252b28b34de22ccfd8dd373af71d2baaf81b0efcb283fbe"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aos-linux-arm64"
      sha256 "9dbe59f43a0b78d5fa5a80f4b5bab2029b46cd65ce11067591e25730e7c2bba8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aoscompose-linux-arm64"
        sha256 "9dbe59f43a0b78d5fa5a80f4b5bab2029b46cd65ce11067591e25730e7c2bba8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/aosguard-linux-arm64"
        sha256 "6c5751198940eb7f22461ad8b45bf2bb849c20b167a74a2b2d4518fb6a466a10"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.914.0/treehouse-linux-arm64"
        sha256 "0deb5f7127402a1385d3b9a700f899e0d696a6cf16414452135c291a800f4478"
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
