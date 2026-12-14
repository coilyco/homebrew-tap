class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.886.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aos-darwin-arm64"
    sha256 "53c5d573e443fd2fe8be508776b6f8a0f2a0468e8b474e60dd01941f83d54e87"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aoscompose-darwin-arm64"
      sha256 "53c5d573e443fd2fe8be508776b6f8a0f2a0468e8b474e60dd01941f83d54e87"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aosguard-darwin-arm64"
      sha256 "7883741e85a1153ad51a838882baa9139a21cd59bdd6e6341c6eff872a09d7ad"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "99660d807a42ba5262b34937123ce370c637d3158b4371560d23121cf4fbd70c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aos-linux-amd64"
      sha256 "9453fcb3e950d80ef5cc8f751a4dca6b67ea33bf75e2f45ce81794ed6b579245"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aoscompose-linux-amd64"
        sha256 "9453fcb3e950d80ef5cc8f751a4dca6b67ea33bf75e2f45ce81794ed6b579245"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aosguard-linux-amd64"
        sha256 "1678460247e57dc3c05eeac557184b279dd57078a96804e3a66aef0d6314475b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/treehouse-linux-amd64"
        sha256 "6263a284814e6fc152517ea2760c748cb5fed79331fb5f8d7dd873a91864c10a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aos-linux-arm64"
      sha256 "30e7e1604f5d40b335ae404df956fbc7af35366919096c80aa381d3f46589185"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aoscompose-linux-arm64"
        sha256 "30e7e1604f5d40b335ae404df956fbc7af35366919096c80aa381d3f46589185"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/aosguard-linux-arm64"
        sha256 "7c480d848644bb7b0d9e058e3ddcbb889335bfd60b494f8c1c1561206ff472b9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.886.0/treehouse-linux-arm64"
        sha256 "ad3e0d3ae6684a05f22c9ad83ee0b512bc978d3fe0be6c62fa599eea764da2ec"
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
