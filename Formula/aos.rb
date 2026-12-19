class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.973.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aos-darwin-arm64"
    sha256 "769f043904ac080fc33d6b6b920254d8e958069509e7cd238502cc098e9f1602"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aoscompose-darwin-arm64"
      sha256 "769f043904ac080fc33d6b6b920254d8e958069509e7cd238502cc098e9f1602"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aosguard-darwin-arm64"
      sha256 "7a1d8601871d19af98a20cac51ffbc30afd7f6bf15acc60b2db33b62e549a276"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f9435ea882ccc51f5a2bf70e913b2edd349768adda77fb4825d010cd6c73ae79"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aos-linux-amd64"
      sha256 "ae6718416f07cd4bf9e94cce142f0d029928b79ac8cb03ffe82b5a8b863565e6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aoscompose-linux-amd64"
        sha256 "ae6718416f07cd4bf9e94cce142f0d029928b79ac8cb03ffe82b5a8b863565e6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aosguard-linux-amd64"
        sha256 "595101d0dce62c818e0ee82b3d68dd1e825267fb88edd5ec598d59101f2d2c26"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/treehouse-linux-amd64"
        sha256 "a63d18ec00b2c689de7e2a5706b4be4eec8b729553ad659e36c9b511156ba7b5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aos-linux-arm64"
      sha256 "11aba7d6d43b204c24c80e476a6e87f32963a6140d7437a1d727cc6ca1351b7a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aoscompose-linux-arm64"
        sha256 "11aba7d6d43b204c24c80e476a6e87f32963a6140d7437a1d727cc6ca1351b7a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/aosguard-linux-arm64"
        sha256 "c08d1467be7ad4659e360d42dd7ce7cd5ed9161a3f9f6849a78ab67ff461d9c4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.973.0/treehouse-linux-arm64"
        sha256 "23561a5de114b4511a45dbf75927c4dae5162c01499439ba2d8a6026ea05381c"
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
