class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.848.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aos-darwin-arm64"
    sha256 "3c78abf11f6c5a740d06b50a017f3f18435c0604580e761d51834f004f28d2e7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aoscompose-darwin-arm64"
      sha256 "3c78abf11f6c5a740d06b50a017f3f18435c0604580e761d51834f004f28d2e7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aosguard-darwin-arm64"
      sha256 "76a4e6ac7e5772a117783666098d415a04e9fcf9fceb5f4a72ed4b0479eafe48"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "605bd64fd9b16ad6d174ea2023f9ef94a0611b35181de334e4c2ef53b941d603"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aos-linux-amd64"
      sha256 "d305bc0ee0cf10c7b7dfdae76807e052dfd8bdb1d6eb594fe41983254bc74d44"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aoscompose-linux-amd64"
        sha256 "d305bc0ee0cf10c7b7dfdae76807e052dfd8bdb1d6eb594fe41983254bc74d44"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aosguard-linux-amd64"
        sha256 "6fa4fdf230e14c4a280306d6f2e28532039668ff6c5b81b85cbbcaaa0c38895f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/treehouse-linux-amd64"
        sha256 "be5f76909016f00086b06067ca4ce295f288ee70d1c91c47a7cf8b2e9f17c4c2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aos-linux-arm64"
      sha256 "f8015cc48593d45e4e98f49138011e3b57af0f8360dc855da265dad9d1e4fed6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aoscompose-linux-arm64"
        sha256 "f8015cc48593d45e4e98f49138011e3b57af0f8360dc855da265dad9d1e4fed6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/aosguard-linux-arm64"
        sha256 "3c04634d67f577ba2f05dab5daf1c50f84bf8493e0653b8eed41d762bdee372f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.848.0/treehouse-linux-arm64"
        sha256 "4eab604c12fb034cdac80939a5b643b4b123d78a1b5caf7fac5087cb53462584"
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
