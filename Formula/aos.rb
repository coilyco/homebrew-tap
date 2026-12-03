class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.769.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aos-darwin-arm64"
    sha256 "aa37d722d20fe0e47152a241769f4fa0f25429c26bce062258b7a74bd337e884"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aoscompose-darwin-arm64"
      sha256 "aa37d722d20fe0e47152a241769f4fa0f25429c26bce062258b7a74bd337e884"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aosguard-darwin-arm64"
      sha256 "c625f94075a0882a8b14da8942cc3434823c6d0156de7be145d8806807a0af9c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1703e1f94b53f8b1dcdda992ee19d5194c8cdfab9a54f55851ee6f4722626bdd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aos-linux-amd64"
      sha256 "1b02f5dbcb733c828077f57f5a0b84da171b574a09bad23194291c58b00c1d94"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aoscompose-linux-amd64"
        sha256 "1b02f5dbcb733c828077f57f5a0b84da171b574a09bad23194291c58b00c1d94"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aosguard-linux-amd64"
        sha256 "8b3509fa8de039d3840af74277c96d58ad1233117482fc02bef7d113c5e87b85"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/treehouse-linux-amd64"
        sha256 "87b6d36b707c2a637ac4bc8822ebdb0ca3e5fcf5e5821930f512162be10ea44a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aos-linux-arm64"
      sha256 "528400a1fdc8d7ca18c865e07be282442c21094786fc3648b90d68fb73c97271"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aoscompose-linux-arm64"
        sha256 "528400a1fdc8d7ca18c865e07be282442c21094786fc3648b90d68fb73c97271"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/aosguard-linux-arm64"
        sha256 "547e6e9f5837d76a8b278018adfd2426c42cc017ffad153e9aa7a73c6a3c9a5a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.769.0/treehouse-linux-arm64"
        sha256 "68cf5ddfe4c460f506a5b689b4d627a3412fe4ad1fe16fd66b6bb34739e5f5f5"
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
