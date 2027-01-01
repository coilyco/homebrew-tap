class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1192.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aos-darwin-arm64"
    sha256 "3123a4ff92ca79c5df003b9692a60d9bf162ceaa09aeec5bb203d0e835629d26"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aoscompose-darwin-arm64"
      sha256 "3123a4ff92ca79c5df003b9692a60d9bf162ceaa09aeec5bb203d0e835629d26"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aosguard-darwin-arm64"
      sha256 "a03e53d3b4544f2a101312961c24ff80c847bfddc848f6417201007d20cc9bb1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "83f44ccb46cd04c2f36679baa2119988099f36f2156936cc992db1593e358b03"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aos-linux-amd64"
      sha256 "1182b4d2d8c6cbfdc2f7d0cf1ae9799cae8524610d9b70d1b597fe5cee5dddc9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aoscompose-linux-amd64"
        sha256 "1182b4d2d8c6cbfdc2f7d0cf1ae9799cae8524610d9b70d1b597fe5cee5dddc9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aosguard-linux-amd64"
        sha256 "86ac335553edb9c3112ccd8f260ff7af86566f5e3b13535ef477e9f7b1cc13db"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/treehouse-linux-amd64"
        sha256 "9f2d260b5c9f21ec53b656847fb337f792d2129c0e0ea7519340442aca100305"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aos-linux-arm64"
      sha256 "e749220d6f17b9e4eba97524946592e5a1a3b568b91a0cf397758fc86fd96e4c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aoscompose-linux-arm64"
        sha256 "e749220d6f17b9e4eba97524946592e5a1a3b568b91a0cf397758fc86fd96e4c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/aosguard-linux-arm64"
        sha256 "4053ddacd127116b318460799dddbd9979baadb8ba313a4439084494b3e304bd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1192.0/treehouse-linux-arm64"
        sha256 "0cce2554d7578c7263ababe794114585c02f4b4ebcd8c948a1e327336bc33164"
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
