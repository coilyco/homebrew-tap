class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1139.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aos-darwin-arm64"
    sha256 "e14a2935088118d9d61832b737c1cd44ef32dee1b75cc735b696ac957eeae12c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aoscompose-darwin-arm64"
      sha256 "e14a2935088118d9d61832b737c1cd44ef32dee1b75cc735b696ac957eeae12c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aosguard-darwin-arm64"
      sha256 "e0b484b2847bebff00a0db186c109f5464044cb1e1be58ad471c8f89017c5cd0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "baacd3ada355902778dffc6c72a3f71265bbd4649ada95c9d09150aa317790e3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aos-linux-amd64"
      sha256 "59ac6a974a919f6a5fc7dc0ea7d0adf8e1cb8601d5cf5ef46ce9678da9afa2c7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aoscompose-linux-amd64"
        sha256 "59ac6a974a919f6a5fc7dc0ea7d0adf8e1cb8601d5cf5ef46ce9678da9afa2c7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aosguard-linux-amd64"
        sha256 "28136d43406748dd98371919a55833930f8ecd2f63af6964e73e9dc7a882d74d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/treehouse-linux-amd64"
        sha256 "42c74ee77c8815e01ea65117cb0713b62ed8ebeafdad05ed69dc3c3633a1540d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aos-linux-arm64"
      sha256 "915d6dd8ea90f5786966811827036895288e3d40741255845683c7c781a7797f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aoscompose-linux-arm64"
        sha256 "915d6dd8ea90f5786966811827036895288e3d40741255845683c7c781a7797f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/aosguard-linux-arm64"
        sha256 "b72e0d0f3c2f133aa13bb86f8512238e785964f56e53727689271745dcac4513"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1139.0/treehouse-linux-arm64"
        sha256 "cf512e60056619a6ce565ced475a483d0b0c535d9435462ce8cb72eb00606421"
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
