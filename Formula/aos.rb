class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1025.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aos-darwin-arm64"
    sha256 "28cfb5d067b236a50fe001ce0fd0be5df71a51cfcbf2739dd0b89f5112c90f2f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aoscompose-darwin-arm64"
      sha256 "28cfb5d067b236a50fe001ce0fd0be5df71a51cfcbf2739dd0b89f5112c90f2f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aosguard-darwin-arm64"
      sha256 "38206f1c30144af6f7ba9921818dccf88f4e775a9f098c9306109a00c83e9438"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dbbd5f0ae743776ef5530d6b9febb7d84fe43d733b4ad5cf1d4774cc66fe4549"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aos-linux-amd64"
      sha256 "1a2240a60e8e19b544bfe3ee8abc06bbc87a89e2e8257c2fae058ab6bdd7d60e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aoscompose-linux-amd64"
        sha256 "1a2240a60e8e19b544bfe3ee8abc06bbc87a89e2e8257c2fae058ab6bdd7d60e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aosguard-linux-amd64"
        sha256 "b9bae126a5bdb3d6309d9937c7ed45aac856e1d870cddda7bb6a4aef8f0d6b48"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/treehouse-linux-amd64"
        sha256 "8c89894ea1d996d3156bcda0cdbae8f5ef7afb4a9ca9e83363decc3076ec0407"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aos-linux-arm64"
      sha256 "9c801cdd42842ce0d0217c8ad9caf8aeb961e3f64c83d1f56c592323d793891b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aoscompose-linux-arm64"
        sha256 "9c801cdd42842ce0d0217c8ad9caf8aeb961e3f64c83d1f56c592323d793891b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/aosguard-linux-arm64"
        sha256 "02c74f3fed66fc146cd16cda3191fe294b5d098c974a71553c86c7310ec6a797"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1025.0/treehouse-linux-arm64"
        sha256 "0716b23ae2a174e244d25ab00e97f07d7292cce2da4784ffc41db6f6337e92a6"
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
