class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.874.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aos-darwin-arm64"
    sha256 "f6ea4a9cadc96426a0a53debf8b30bcca3f3e1de7215cd8d0a5850b6b82fa107"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aoscompose-darwin-arm64"
      sha256 "f6ea4a9cadc96426a0a53debf8b30bcca3f3e1de7215cd8d0a5850b6b82fa107"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aosguard-darwin-arm64"
      sha256 "af410ad5fba6fabeab679755b9aea09ec89f4354427ec711f7b0fe74c7f25bd8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4b66acb522d40e400f03e94f00943dc740cab628996f9a759285ee2be0c5850f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aos-linux-amd64"
      sha256 "442cbcaf5bc3020bb81231cbd5f7337b8cd81e46adf030a8fce28e43998398b2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aoscompose-linux-amd64"
        sha256 "442cbcaf5bc3020bb81231cbd5f7337b8cd81e46adf030a8fce28e43998398b2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aosguard-linux-amd64"
        sha256 "09dc0572289b85291b3dc211b07c7f2b3634edd2dc68a12411f0b56beb129948"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/treehouse-linux-amd64"
        sha256 "632c42ba4a8605daa6743d3ad1991cd97a8c45e79f558a6a7eafeededd37fcb3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aos-linux-arm64"
      sha256 "93c3a63fc2758dea0fb101db62b77da61c4662e406f97ecdbc5c27a0725bdad3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aoscompose-linux-arm64"
        sha256 "93c3a63fc2758dea0fb101db62b77da61c4662e406f97ecdbc5c27a0725bdad3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/aosguard-linux-arm64"
        sha256 "3cd4dc6154d810c58a9d9a5f2174069c85ea4c2b1daa16c67da54a886a07d1bb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.874.0/treehouse-linux-arm64"
        sha256 "3da8a74eb4d7310d750391fec88e48ab91970c94e140a9c2c732db01e349556c"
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
