class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.821.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aos-darwin-arm64"
    sha256 "b0b5138823474c577f8090f487b9d66f60ea407d3e082b37e8dc3ff00ff5b221"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aoscompose-darwin-arm64"
      sha256 "b0b5138823474c577f8090f487b9d66f60ea407d3e082b37e8dc3ff00ff5b221"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aosguard-darwin-arm64"
      sha256 "e40c50e63172962e568cbed16eb9600a93a4ebd02510e8998897e5b31cd8b10c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "52097c1a51ba836767667a7ee7fc689e45855b379e1e1f378bf9044185e7f278"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aos-linux-amd64"
      sha256 "15128aaf2c0eef0f31b9f7a99c840f84d2c8c8d333e94963c76929881a2dbdc9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aoscompose-linux-amd64"
        sha256 "15128aaf2c0eef0f31b9f7a99c840f84d2c8c8d333e94963c76929881a2dbdc9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aosguard-linux-amd64"
        sha256 "a452c2316cffdb5ec5924397d1941c0cfc21268448be9a6afc8b1e18ebbfcbee"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/treehouse-linux-amd64"
        sha256 "76e58ab8e1730492e28ba84007e95da3957b282d3a7584cbf358735a3eea79cf"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aos-linux-arm64"
      sha256 "877b81f14f82b03d8d97bdce54f72d08f765bb80f0eb0b11f0b6e4c98bf6375b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aoscompose-linux-arm64"
        sha256 "877b81f14f82b03d8d97bdce54f72d08f765bb80f0eb0b11f0b6e4c98bf6375b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/aosguard-linux-arm64"
        sha256 "61af2257e5326679ed6e665e0b85b09b0a40ce701886467259c4b15e77a78601"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.821.0/treehouse-linux-arm64"
        sha256 "16f09f35b84c440e6125ee8b765ad72b2dbbb154835011c4a6422b844df92243"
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
