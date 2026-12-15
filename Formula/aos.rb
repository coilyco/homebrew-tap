class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.951.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aos-darwin-arm64"
    sha256 "0ea290b6ac92c19651dce51998e64e0d226e8253cb64e5e52b3a6db8dc4cf8f4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aoscompose-darwin-arm64"
      sha256 "0ea290b6ac92c19651dce51998e64e0d226e8253cb64e5e52b3a6db8dc4cf8f4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aosguard-darwin-arm64"
      sha256 "521d4f0c8db02404f733b0dbb1c2d6e63537d6c09ac9a0b75ed8cf7acaca10a7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e13b63b4efba606973300ccc26398fed82fe088841cc7b684ec49ce7a7b91762"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aos-linux-amd64"
      sha256 "264aee509fa700a8b5864dfa990940c14631c48b0ec69431cd9ae56c1f53eb91"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aoscompose-linux-amd64"
        sha256 "264aee509fa700a8b5864dfa990940c14631c48b0ec69431cd9ae56c1f53eb91"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aosguard-linux-amd64"
        sha256 "56d1433e3e8ff70cf293305ea6e0cf9dbd48d78898420523fbb46fbecfa10938"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/treehouse-linux-amd64"
        sha256 "7a21f920cd1b6b8fd3baeb35ea1bf6ff3a2790bf047fed04f02c47f678383953"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aos-linux-arm64"
      sha256 "e2857f0388fc69c0964262c85ca9bd1046bc3d54adaf150485813069f5291690"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aoscompose-linux-arm64"
        sha256 "e2857f0388fc69c0964262c85ca9bd1046bc3d54adaf150485813069f5291690"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/aosguard-linux-arm64"
        sha256 "d9a33cfd54efc880694709c8dbf4e2d145d2554bc5069d0452d28ae51740c6a9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.951.0/treehouse-linux-arm64"
        sha256 "99288a8cf6496375ca0c19d643eb704ebe8c5fb70cbcb2926d683b56f09aa46b"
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
