class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.963.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aos-darwin-arm64"
    sha256 "42397f5bf92f3267c7fde9f9d1921460cd5594ef04c905fcfc34c1e2fffd6dea"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aoscompose-darwin-arm64"
      sha256 "42397f5bf92f3267c7fde9f9d1921460cd5594ef04c905fcfc34c1e2fffd6dea"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aosguard-darwin-arm64"
      sha256 "41895c87a729221314057caf0b6dca4ef4ea9b9376c4324b201dcd07073828ea"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "77e6503714ca1e813d118848968b23a0103f03a066f228da8208abaec3b1c92b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aos-linux-amd64"
      sha256 "a8bfa4940014fc0159ae1f598dfe4f0feb1271ed265b664d34e791620cfd9466"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aoscompose-linux-amd64"
        sha256 "a8bfa4940014fc0159ae1f598dfe4f0feb1271ed265b664d34e791620cfd9466"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aosguard-linux-amd64"
        sha256 "67d3100666e4bf08c0dcfe0800f5d80cbaec36d2a8c82f2d77d13d5265ed5437"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/treehouse-linux-amd64"
        sha256 "b884e0de3c12a6bdf2a0ce5539e26a63a42cd9706caf998c71d0bac7c6141efc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aos-linux-arm64"
      sha256 "c470f31ef0c676cf9540c9c96fa501f9e71ebf43f45fcff4d31a158e990b6b00"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aoscompose-linux-arm64"
        sha256 "c470f31ef0c676cf9540c9c96fa501f9e71ebf43f45fcff4d31a158e990b6b00"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/aosguard-linux-arm64"
        sha256 "ca786a12d262a88c359b3f0506bf48bf42b91290e220c05cc6816fc2884e5aec"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.963.0/treehouse-linux-arm64"
        sha256 "0dd66a9f668062aecca206fcece2364ffcd5ae073ac5326f771d6f7cc289aa93"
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
