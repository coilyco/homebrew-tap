class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.956.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aos-darwin-arm64"
    sha256 "a8e5c2b5644ba517eff5aeebc4482768678d905819a88f782f74ce23f5b2453c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aoscompose-darwin-arm64"
      sha256 "a8e5c2b5644ba517eff5aeebc4482768678d905819a88f782f74ce23f5b2453c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aosguard-darwin-arm64"
      sha256 "ce5dc2ac9f013a6d4a2381b22eaf291cb5484afe82bc2b3c70b5fa952b95c0cd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1997a0653b0d91ca46fc74d94957b1dd2a334b57aacf299c8ee7fdb43762084d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aos-linux-amd64"
      sha256 "840858d0008b74644b4ff6436c42ce11560d1fca84f2c38c98d0bad0be9df659"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aoscompose-linux-amd64"
        sha256 "840858d0008b74644b4ff6436c42ce11560d1fca84f2c38c98d0bad0be9df659"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aosguard-linux-amd64"
        sha256 "392b8f6f56a6186920ccb6c572f2d69b6894d4a50bdd790e24948c3ce3bfe52a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/treehouse-linux-amd64"
        sha256 "22705b2f18161ccd139cb3f97e2a4fb91ae27bd181918b81f71c4d1334650446"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aos-linux-arm64"
      sha256 "a089fb72f0307496eff672b55416cbd10e04e1ee9f9e5658653d6320954905c0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aoscompose-linux-arm64"
        sha256 "a089fb72f0307496eff672b55416cbd10e04e1ee9f9e5658653d6320954905c0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/aosguard-linux-arm64"
        sha256 "6a88afd2d246801c56624cf18069c8fc1740198783e36462c6c64f1431cfeef7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.956.0/treehouse-linux-arm64"
        sha256 "a991cdb5c512082391f371ace0d1a7cc3d2defb2a1d7baa39e1ca9623d06401c"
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
