class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1064.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aos-darwin-arm64"
    sha256 "1a5e51705c769b32490266afda8f67f3d0b4910777c99ca32cbcf3f3400d8418"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aoscompose-darwin-arm64"
      sha256 "1a5e51705c769b32490266afda8f67f3d0b4910777c99ca32cbcf3f3400d8418"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aosguard-darwin-arm64"
      sha256 "af96d429758828c854723a53e1e71ad0496a4c34d9d6403b804a5ae65ff078ca"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a634aa43a6da13a1683bddbf7d8f6b4169c6611fe94bdeee5fa9fa2ebccb1a1a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aos-linux-amd64"
      sha256 "5419a040f7b4fc174a471c888068289a1c1cee7aa18caa1dff0ea7e3967f73ba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aoscompose-linux-amd64"
        sha256 "5419a040f7b4fc174a471c888068289a1c1cee7aa18caa1dff0ea7e3967f73ba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aosguard-linux-amd64"
        sha256 "72b0072f52d0c11a1e7c48f80f7d56d39bbdcad2bcf4350219cc3ec07d20555f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/treehouse-linux-amd64"
        sha256 "a5ec3461bb34f71d64af58cdcd40cc62132022c9f2128cb4a95b3e538bd6f8bb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aos-linux-arm64"
      sha256 "f93bb8d86e790cf7aef9cc8959cfaa93e82703c998851448e0c37b630782d0a6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aoscompose-linux-arm64"
        sha256 "f93bb8d86e790cf7aef9cc8959cfaa93e82703c998851448e0c37b630782d0a6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/aosguard-linux-arm64"
        sha256 "7b661e75d8f48715021ebfe31b41d2c8a8ef3bb58c256e66c2d881df029d73e8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1064.0/treehouse-linux-arm64"
        sha256 "b7665258fa5ee13ea1d9bcd2906c48845779fd29d886cb0a13763a5db67f0a14"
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
