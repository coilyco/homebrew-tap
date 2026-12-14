class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.862.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aos-darwin-arm64"
    sha256 "ce8660e86d290758a54053455f3c2e0e847c2ce6f514faf3c9a96497d95312cf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aoscompose-darwin-arm64"
      sha256 "ce8660e86d290758a54053455f3c2e0e847c2ce6f514faf3c9a96497d95312cf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aosguard-darwin-arm64"
      sha256 "796c964ae53ad9919df6042f9adfa27e72ad7814b9e18fb5ae4ec18270b92682"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "37d06bb5e58c759b505a5014222e7a5d3598ebc0e04fbd4ea39eb420e173c022"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aos-linux-amd64"
      sha256 "5827a5e6f04e5a839198f379abe08db22bfdf555430472d72859c1107ba4efcb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aoscompose-linux-amd64"
        sha256 "5827a5e6f04e5a839198f379abe08db22bfdf555430472d72859c1107ba4efcb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aosguard-linux-amd64"
        sha256 "b3abbb745c1d258b8cf9e53a5024527024596bcce87ea97215853d9f6aae4753"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/treehouse-linux-amd64"
        sha256 "bb440dca1488c78f57a3ba537a7ebf34af236ccfd6a88140c1ba45ee466618e3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aos-linux-arm64"
      sha256 "3544daba1a3261e10fccaf7ac1cddbf23954e3f8babbdd5bff0e9b4a99e7c02c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aoscompose-linux-arm64"
        sha256 "3544daba1a3261e10fccaf7ac1cddbf23954e3f8babbdd5bff0e9b4a99e7c02c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/aosguard-linux-arm64"
        sha256 "f8f83ced766e215babae5e572d250cec4b617c36eb3a25102cb5c318b0bbff2e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.862.0/treehouse-linux-arm64"
        sha256 "b9ed96c86b49117dc5e7d01e70c30f0cf0945b30f271d08a90bfddac2d64bf74"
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
