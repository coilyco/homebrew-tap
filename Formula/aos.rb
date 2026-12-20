class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1022.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aos-darwin-arm64"
    sha256 "91d50df84386fee6391236df062021bb34eb187d5d511c4dea7b52090fa0abc6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aoscompose-darwin-arm64"
      sha256 "91d50df84386fee6391236df062021bb34eb187d5d511c4dea7b52090fa0abc6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aosguard-darwin-arm64"
      sha256 "d9887cd17b03c461fa2bd76e52b62ab99480480bfcaf40f5abd5a908671463fa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a6f04b24539fc354e739e6e84b4cbd253d53b693675a85e6ec9d094e2d6947c3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aos-linux-amd64"
      sha256 "aa8a3ede5f0f30f0bd7643e8b19d53960a84bf2105fdfcd6c1f86288be5ecd8b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aoscompose-linux-amd64"
        sha256 "aa8a3ede5f0f30f0bd7643e8b19d53960a84bf2105fdfcd6c1f86288be5ecd8b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aosguard-linux-amd64"
        sha256 "2fe7a22a87fd2c188ecf92016fb4d5383ec3bcd7f7e4c04a863d532e675748e1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/treehouse-linux-amd64"
        sha256 "166c05fe2e4bcf0a40b8defd7fe2b4612951369013983e0840e39c7eb86bfe0c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aos-linux-arm64"
      sha256 "2effaec7d4dd096cdc56783baa4b66361ca96126e82701f04f5474b79837426f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aoscompose-linux-arm64"
        sha256 "2effaec7d4dd096cdc56783baa4b66361ca96126e82701f04f5474b79837426f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/aosguard-linux-arm64"
        sha256 "e60b1197c4fa84e53b1e01daada9abb81fa31f03d07c6933b1796f571533546b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1022.0/treehouse-linux-arm64"
        sha256 "1ebd94b434a4135f54a99844b934feb7f3ee09ed2bcb7f7f34c6d8f8fe6104c1"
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
