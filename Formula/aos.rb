class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.842.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aos-darwin-arm64"
    sha256 "60a3c62c31037972c9ff92348b6ec2bb945ad99ba46d3d69f18759d14a88c3f8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aoscompose-darwin-arm64"
      sha256 "60a3c62c31037972c9ff92348b6ec2bb945ad99ba46d3d69f18759d14a88c3f8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aosguard-darwin-arm64"
      sha256 "97cc1548a409db4197defd7cd9e2a68df3bb90381957303d08138e46c32d4865"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b3183b7e8761e7c48db97a1375558dad4ac7162dddfe2fc011f395dd34817f39"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aos-linux-amd64"
      sha256 "50601a3616d280aaed5f99a70ac436b51f12aa8f91ad5b02802ed9610603390e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aoscompose-linux-amd64"
        sha256 "50601a3616d280aaed5f99a70ac436b51f12aa8f91ad5b02802ed9610603390e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aosguard-linux-amd64"
        sha256 "fe4769de632c20a9d3216a53e9320f537d328c2ffec30dafd52057ffc2499dee"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/treehouse-linux-amd64"
        sha256 "eaded41af2a9fdab9f3590a30008afff65778d27d7ba22759b06722aa855c1d8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aos-linux-arm64"
      sha256 "ade9682bc4e77303e34894bb61311c24b0fb9bfe6b2dae1ac2630f131e46bed3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aoscompose-linux-arm64"
        sha256 "ade9682bc4e77303e34894bb61311c24b0fb9bfe6b2dae1ac2630f131e46bed3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/aosguard-linux-arm64"
        sha256 "58b302ee95ff626bb508eeb515393ade6f279026bd49a8012af7a3d3d4e6c701"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.842.0/treehouse-linux-arm64"
        sha256 "13c4aa11574b5fe8aab8e745f801826b255abf85e425cea950967d1aa7e26a1f"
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
