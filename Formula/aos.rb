class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.761.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aos-darwin-arm64"
    sha256 "54220421e4bb91519331f99365b6d6c1d8b382d21796baf2610abe0f239c017b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aoscompose-darwin-arm64"
      sha256 "54220421e4bb91519331f99365b6d6c1d8b382d21796baf2610abe0f239c017b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aosguard-darwin-arm64"
      sha256 "5a73d98b588907f85b525a3361c9052970e28211d9d2b971b4579d5001b093f2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3fa7b12dceda2abea3bb63c38566fab903846e0288f72807d0cbc031bfe35bc8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aos-linux-amd64"
      sha256 "ad97486752f3a96a3fc21375629873cf3a08fa17b0e02ad6d6c7d6013878b8f1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aoscompose-linux-amd64"
        sha256 "ad97486752f3a96a3fc21375629873cf3a08fa17b0e02ad6d6c7d6013878b8f1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aosguard-linux-amd64"
        sha256 "d21fa98c1230153eb3dcd1b4c31b585a2ce90f390d061b319f7b0d47d74037ec"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/treehouse-linux-amd64"
        sha256 "30c1bfc656b1565947e1f881cb4572f41b74e2421be9d8af4dca0989d65353fc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aos-linux-arm64"
      sha256 "bdeab8cd07e0fdc3b894835f5053cb98acaea6fc8ebbc34e3e9fe1f38d674961"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aoscompose-linux-arm64"
        sha256 "bdeab8cd07e0fdc3b894835f5053cb98acaea6fc8ebbc34e3e9fe1f38d674961"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/aosguard-linux-arm64"
        sha256 "015c1ee14b6808dfe4091e34b7ec842fa7a04f4e76a0b02cf56ac8f9ac152f11"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.761.0/treehouse-linux-arm64"
        sha256 "69ce3b20882d05c003af7eedc3ea2c2a7ed57b16af8018bc872574005e2a9a8e"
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
