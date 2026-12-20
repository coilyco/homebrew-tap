class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1023.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aos-darwin-arm64"
    sha256 "fab65ba35d6c0bfb125fd522e16a3b6877bee273a4c6752fce7b0e68f065a4c2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aoscompose-darwin-arm64"
      sha256 "fab65ba35d6c0bfb125fd522e16a3b6877bee273a4c6752fce7b0e68f065a4c2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aosguard-darwin-arm64"
      sha256 "c42b63f972527c5edccca36e056705d3b79a97d4ec0a179f0aca1960b7b4d9bd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "db8fc05cf2522a1b826622e1dafaefc1815561bc2b436c4d1b900c1f5845b367"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aos-linux-amd64"
      sha256 "f136c29e7a771e61068d03f7111cc9987702222753d6ce2a99da480a525204ac"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aoscompose-linux-amd64"
        sha256 "f136c29e7a771e61068d03f7111cc9987702222753d6ce2a99da480a525204ac"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aosguard-linux-amd64"
        sha256 "8b7349f052b9d330c4e202e557af833d56182a1a02c439ead3b3dc73a18bf356"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/treehouse-linux-amd64"
        sha256 "a297a8ad33980a210a847eb3421d5e2c34e35e0adb52c51f7bfdc9f0740f65c9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aos-linux-arm64"
      sha256 "64bb1e6ced0feac3f1f794d85671a4ac0ef0fe860ea0ff44cf7cdbc4c62f778b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aoscompose-linux-arm64"
        sha256 "64bb1e6ced0feac3f1f794d85671a4ac0ef0fe860ea0ff44cf7cdbc4c62f778b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/aosguard-linux-arm64"
        sha256 "f300bef66b7b82df93692537f0907348500e237afe309bb4b41b52e64613eb96"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1023.0/treehouse-linux-arm64"
        sha256 "3c6ab3aec81a1c5b9e71f5cd0ac6acf36c7ea118bfedcff8561b9b19833076af"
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
