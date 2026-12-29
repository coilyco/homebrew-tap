class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1149.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aos-darwin-arm64"
    sha256 "e0ff5c5cb1588df446c526437052ec33894a98e293240e0f6571b58ccaaef22b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aoscompose-darwin-arm64"
      sha256 "e0ff5c5cb1588df446c526437052ec33894a98e293240e0f6571b58ccaaef22b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aosguard-darwin-arm64"
      sha256 "17e9537301ebcf6948d699e6add353015bbdada8ee8884eaacb8998b02655af4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "27fdae9ae5014f4429e2c839990239f53ff1d305cf531fcc2a24d63b9784e866"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aos-linux-amd64"
      sha256 "1a5488c6171e570fd24488533251841995afaff9bcc5679b4e8c7e0a76c20559"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aoscompose-linux-amd64"
        sha256 "1a5488c6171e570fd24488533251841995afaff9bcc5679b4e8c7e0a76c20559"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aosguard-linux-amd64"
        sha256 "dc5548137b0aa2a6bab513d5eddb630740ba3d367a7930be67eeeba8b4ecfda4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/treehouse-linux-amd64"
        sha256 "ac7bb4989dc7539c3d8ad437148c8c5ae259856514dbbac344776330fed879c3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aos-linux-arm64"
      sha256 "5e154c5d11540824c027e8aa0553f39d8a7a45620eac5a1c8919df271cb38b77"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aoscompose-linux-arm64"
        sha256 "5e154c5d11540824c027e8aa0553f39d8a7a45620eac5a1c8919df271cb38b77"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/aosguard-linux-arm64"
        sha256 "8d1f3e457ea9c490d34bc82e93d8de97a8c06b35941df7bb0d99f0ae0248c1d9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1149.0/treehouse-linux-arm64"
        sha256 "341ecc4efc42bb853b2634f58d8d411b4ef273f7cbc1e934557d08a17648dc8b"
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
