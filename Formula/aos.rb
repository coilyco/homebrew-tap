class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.655.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aos-darwin-arm64"
    sha256 "b992b6c7e382b7d597bd43cb58121a017138393fa5f3bbc283b9cac706a4c424"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aoscompose-darwin-arm64"
      sha256 "b992b6c7e382b7d597bd43cb58121a017138393fa5f3bbc283b9cac706a4c424"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aosguard-darwin-arm64"
      sha256 "39099aa59e8b1daec444f75823cacfe2f7fe6e9a122b9ce53c60941eecc670f9"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d885f35516ad863e5d621a062018c18b3de4b9426c78c65c1f23bc40b4dd2b8f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aos-linux-amd64"
      sha256 "b6d795d229b7bf7ced44317d588b4b2542c9e47460d173a19824de38be010821"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aoscompose-linux-amd64"
        sha256 "b6d795d229b7bf7ced44317d588b4b2542c9e47460d173a19824de38be010821"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aosguard-linux-amd64"
        sha256 "dc5d04b650dcb099e76099da94e4076b3b0a53313c80bc0476945257048153e0"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aterm-linux-amd64"
        sha256 "7622e00b2d3fb1f37b3848da83b3ed7cfc982534a4839da92e349f7efb38b02a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aos-linux-arm64"
      sha256 "23d8155c3863ca019bdb0237b6c7688b8caee9d0ba82e085ea9324d1a80bdefe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aoscompose-linux-arm64"
        sha256 "23d8155c3863ca019bdb0237b6c7688b8caee9d0ba82e085ea9324d1a80bdefe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aosguard-linux-arm64"
        sha256 "af1db86a500c1907d05ed237a473e1d11823d83b4d4222dd1c6ad15b25b13424"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.655.0/aterm-linux-arm64"
        sha256 "cef2ff66d860c71e8a43c5f1f34edc27182c69f411f69d3bd9ab30fbebafdeac"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
