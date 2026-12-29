class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1162.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aos-darwin-arm64"
    sha256 "6433dc8d1d197dce3dfee3d5affdbcb6b593de051e6e1d9b7e72146747850c39"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aoscompose-darwin-arm64"
      sha256 "6433dc8d1d197dce3dfee3d5affdbcb6b593de051e6e1d9b7e72146747850c39"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aosguard-darwin-arm64"
      sha256 "9547f568c4eb2b3f62759db32efba4502f7f5094fc0769a0d06bb7c911db469f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "831d6e65a1f9f0156d9f1be082b173894a192912256d51f2b8d3db5bd42526a0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aos-linux-amd64"
      sha256 "7fd2979c32ab7bb7599ff5854d81f366119dc8a261cb0e96be799357dd9987ef"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aoscompose-linux-amd64"
        sha256 "7fd2979c32ab7bb7599ff5854d81f366119dc8a261cb0e96be799357dd9987ef"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aosguard-linux-amd64"
        sha256 "d2baca2d597aa69ff1cb03a1ecd19df8714f4f954806378381d53838b61384d4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/treehouse-linux-amd64"
        sha256 "ba9a3765c34a5e1cc7b2b88380ff83232aaec1210c5fd9ed467f22f2c2c9d0d7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aos-linux-arm64"
      sha256 "6853fcd1aae96fb6dee4ddbd6d8f32dc2ac79f0de3209662830a03c83a3bd985"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aoscompose-linux-arm64"
        sha256 "6853fcd1aae96fb6dee4ddbd6d8f32dc2ac79f0de3209662830a03c83a3bd985"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/aosguard-linux-arm64"
        sha256 "4ce0d21ac73e96c18a3b18806adfaf439bbcfeaaa56974123e211240475fe582"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1162.0/treehouse-linux-arm64"
        sha256 "5eacd594b5986e21678ade9ea75db34296b9da14a9866f354e16773dd7e38171"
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
