class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.797.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aos-darwin-arm64"
    sha256 "2c2dfbcdfbde03dfd34332c6c44a84597f85b8b88af4e2e9fb5e8b48d4e4eef8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aoscompose-darwin-arm64"
      sha256 "2c2dfbcdfbde03dfd34332c6c44a84597f85b8b88af4e2e9fb5e8b48d4e4eef8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aosguard-darwin-arm64"
      sha256 "3b0b256300f9e0456fe77a4f951f21f76470a13eb021d673a82b5dd9516b72c8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b2a4c5ebb4d68ba00b9398c77751afe411f502967646373b9faed6a528adf831"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aos-linux-amd64"
      sha256 "01d6138a797b5e5085cc6e4700f2767db617c2af1197f7e999288b3e42467a9d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aoscompose-linux-amd64"
        sha256 "01d6138a797b5e5085cc6e4700f2767db617c2af1197f7e999288b3e42467a9d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aosguard-linux-amd64"
        sha256 "8e544fc6ee2c0d236dc4192eb49a32da35c3ae58e2a80ba42b825180680d8362"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/treehouse-linux-amd64"
        sha256 "d4223fd037a516ae1a95492d58fe53b219a6346ba85aaaeda478d1df008e150a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aos-linux-arm64"
      sha256 "86fad9f7e09cf40e5ea111d9a8ecbc108d1b2f064b0d37f2f2cbc7ed1cc22a90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aoscompose-linux-arm64"
        sha256 "86fad9f7e09cf40e5ea111d9a8ecbc108d1b2f064b0d37f2f2cbc7ed1cc22a90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/aosguard-linux-arm64"
        sha256 "616654c05d99014e7edfbdf098eb60475b7b2f24a0c8b8ec4dd850b6ba24d219"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.797.0/treehouse-linux-arm64"
        sha256 "9e50298a5d6de54421236b9154a96be7907f16ca6e7b0f74a3346d465da57e81"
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
