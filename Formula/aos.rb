class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1175.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aos-darwin-arm64"
    sha256 "42d2471712e1633bbadb266e76906dc4667b06d5f6cea17d8ea1cc54a7e156aa"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aoscompose-darwin-arm64"
      sha256 "42d2471712e1633bbadb266e76906dc4667b06d5f6cea17d8ea1cc54a7e156aa"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aosguard-darwin-arm64"
      sha256 "68a794eaf1492c21bd32645ce56df659afc0a6b6389cd78268ab7bb204587506"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a176f7ce545ee19841d581918bb9f2d37d5d3ff9f00786f63350103adac8392a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aos-linux-amd64"
      sha256 "2c53e183f700eecc70abe518b8419b254b6ecdb458e1d3ca4a824e9d978f0c5d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aoscompose-linux-amd64"
        sha256 "2c53e183f700eecc70abe518b8419b254b6ecdb458e1d3ca4a824e9d978f0c5d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aosguard-linux-amd64"
        sha256 "f8f0fb14c37679a7e2a2f331ce4098460c6e9385053191a8177c9b5b96479e7f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/treehouse-linux-amd64"
        sha256 "887f228d26a0087d534a1feda5b3917e7d9d10cd28f231f8cfa0dd9931448c2c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aos-linux-arm64"
      sha256 "66bb9f4ea16e2018b1f2c9717ef103198d5d9f48ccb7558435c76f67bc5f07df"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aoscompose-linux-arm64"
        sha256 "66bb9f4ea16e2018b1f2c9717ef103198d5d9f48ccb7558435c76f67bc5f07df"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/aosguard-linux-arm64"
        sha256 "c74b68086cf647f5e607a6546fce7b5369293af772e36cc4182cf7d9ff6738a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1175.0/treehouse-linux-arm64"
        sha256 "fc59e68afa9e151670852fa45577cb5a654a919ffa4cdcb2a294a7d69bccdef1"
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
