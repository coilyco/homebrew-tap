class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1079.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aos-darwin-arm64"
    sha256 "ef6bda3826243dfcd8faffaa8a562303dc22c58c0d563e6d4d179b84844f0d3a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aoscompose-darwin-arm64"
      sha256 "ef6bda3826243dfcd8faffaa8a562303dc22c58c0d563e6d4d179b84844f0d3a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aosguard-darwin-arm64"
      sha256 "78a61e6d97e761f6d858d6a65d5e151fcf77355c626393c3f19fe61bc01eabd2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e838a94bb128264af23accd321ec3d8336e7275ab4546d2778d177ee9b760c0c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aos-linux-amd64"
      sha256 "6c2655f2dee2c802494bcb8fbcb8cf9730c10d092081f2352511ca756b92f8f9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aoscompose-linux-amd64"
        sha256 "6c2655f2dee2c802494bcb8fbcb8cf9730c10d092081f2352511ca756b92f8f9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aosguard-linux-amd64"
        sha256 "6ea01ce14e31635e79847c22bec5ff227b241ba228df8eac5a90640647ff8633"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/treehouse-linux-amd64"
        sha256 "762e63465acd2ddf1761548ba3f38eefd2474f2866eed882cc18a2f71f8302c7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aos-linux-arm64"
      sha256 "e0f6fff1b8b7bf1bcfffbdcc9aaf6fbee37ebef7c7f19500a1fdf39b1b6a4193"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aoscompose-linux-arm64"
        sha256 "e0f6fff1b8b7bf1bcfffbdcc9aaf6fbee37ebef7c7f19500a1fdf39b1b6a4193"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/aosguard-linux-arm64"
        sha256 "9a5011ca9ff419d9a4aa8c1cc9bfac288d4a3c6a566f4b781a8683ae033faff6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1079.0/treehouse-linux-arm64"
        sha256 "ecb1440f45c2aff4998a804d412c7f7a76829f7189eb99eaa6aa938f9318f346"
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
