class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1170.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aos-darwin-arm64"
    sha256 "9a8deacd80598cb0530520361964cdb34480305f3c89d59a49dd96785b420c7d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aoscompose-darwin-arm64"
      sha256 "9a8deacd80598cb0530520361964cdb34480305f3c89d59a49dd96785b420c7d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aosguard-darwin-arm64"
      sha256 "012b6a97644e76cf123ca7893486eb6700013d3b4f31c97b1307d9fb6336ed66"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "eff70f4cbe3798efcdd174f229b816a8fe4c066ae915a6be9b1362a516962bcd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aos-linux-amd64"
      sha256 "6d20456c6dbf66c49e33e5ac35e15f2d870b8df8aa7a54b3a8412fa6143ccaaa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aoscompose-linux-amd64"
        sha256 "6d20456c6dbf66c49e33e5ac35e15f2d870b8df8aa7a54b3a8412fa6143ccaaa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aosguard-linux-amd64"
        sha256 "5e61c1e7702aaeea2fe2efdf81c89e59147ebf8fed435ef4f36e3f47a443cee4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/treehouse-linux-amd64"
        sha256 "201e6020e8aaae548bfaff0876b5a4469f0d9eabb9c8d55051eb913b2b2007ec"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aos-linux-arm64"
      sha256 "bf3adaa9cd631c3e1f9e7a307b5510ed4d861c0d6bc7ab69513207037c2a020e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aoscompose-linux-arm64"
        sha256 "bf3adaa9cd631c3e1f9e7a307b5510ed4d861c0d6bc7ab69513207037c2a020e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/aosguard-linux-arm64"
        sha256 "6c58d04906955a01f9fa34430bc1cb375f488363fbc5cd0632f511808f73e142"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1170.0/treehouse-linux-arm64"
        sha256 "d6564bdd58a64651f672bb677142c0e9540560bfb533541dda02b3031449f655"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
