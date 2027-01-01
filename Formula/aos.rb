class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1194.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aos-darwin-arm64"
    sha256 "e3d60d9b9289a4f00036cd46f952c8e1775eb1aa597433a82752a7ac16ec118b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aoscompose-darwin-arm64"
      sha256 "e3d60d9b9289a4f00036cd46f952c8e1775eb1aa597433a82752a7ac16ec118b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aosguard-darwin-arm64"
      sha256 "563ed0aec35e03efb1dd8a7158bb8bb2d8964b428bd35cba09d74fa582fafe91"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f035b2d2d4eb09f5b1a808fc230dfb3ddde8934ac3a3ab9c12178529dcd5b52d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aos-linux-amd64"
      sha256 "0d80e1904839c809bfa47ee30a7fc4457a3723f5682dc4a6d416d782965253a7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aoscompose-linux-amd64"
        sha256 "0d80e1904839c809bfa47ee30a7fc4457a3723f5682dc4a6d416d782965253a7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aosguard-linux-amd64"
        sha256 "c9f582eee2aa26017e5384d2433e6f4b4d8771a34751d9a15fc4f7bc44b905f0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/treehouse-linux-amd64"
        sha256 "74adba05692d461d52fd30bf9012d930bd31544aae712a0b91b1e89408075d26"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aos-linux-arm64"
      sha256 "2bc4f5c0a8a528f80dc828ddae8e5951310b08f431c911ebcd1fab8d1b8a14b0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aoscompose-linux-arm64"
        sha256 "2bc4f5c0a8a528f80dc828ddae8e5951310b08f431c911ebcd1fab8d1b8a14b0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/aosguard-linux-arm64"
        sha256 "e14e07a97b9fffddbdab44bf9dd917d031e3561d6416b75e3236812b7a5a8025"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1194.0/treehouse-linux-arm64"
        sha256 "45b426af938a1a0558fe8d2005d251fb23e3d26a2376174dfeb6ec1eabcec9f9"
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
