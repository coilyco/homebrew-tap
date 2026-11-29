class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.705.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aos-darwin-arm64"
    sha256 "5740987fca24598e65ebd2e4996814725b3384b87e40832aa11729f859747aac"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aoscompose-darwin-arm64"
      sha256 "5740987fca24598e65ebd2e4996814725b3384b87e40832aa11729f859747aac"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aosguard-darwin-arm64"
      sha256 "e3095de4b02b268fbedaa0325d268261ebeb6d00320fb3b28478d83fe4d8b844"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d0d8fd792314be6300a29478df0344e6320086e302ae9f95d6e1e5c4e3531692"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aos-linux-amd64"
      sha256 "f5e83c2ec5094a739b73d5b7e40469357eaeaaac42d6dfd1476e87e80e9e0587"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aoscompose-linux-amd64"
        sha256 "f5e83c2ec5094a739b73d5b7e40469357eaeaaac42d6dfd1476e87e80e9e0587"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aosguard-linux-amd64"
        sha256 "0d057596c001682d0868aa4e0c692dc19a33c1d3320a4fae1e8693177663f6e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/treehouse-linux-amd64"
        sha256 "3625bb7461fb981273b66a9a8bc47b8165597ed6d2676be9cb071c6b7adf2658"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aos-linux-arm64"
      sha256 "84f600efd357343d3dae205a2c7d19bfc59ddb0eeee15a1227846a281cc83fec"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aoscompose-linux-arm64"
        sha256 "84f600efd357343d3dae205a2c7d19bfc59ddb0eeee15a1227846a281cc83fec"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/aosguard-linux-arm64"
        sha256 "4a573f2f1dbdefb155f9989493d3781e80928ef3d09640edb06de2f20cd7337b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.705.0/treehouse-linux-arm64"
        sha256 "e361cfbe36200399c49bc6eed8624d0bffba01043ea9407ebbb6113815b535b1"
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
