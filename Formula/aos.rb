class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1164.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aos-darwin-arm64"
    sha256 "ffdef611f44f77a2dc391c203bbee1a7d695a53ba982bfed03a7370a7af8c669"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aoscompose-darwin-arm64"
      sha256 "ffdef611f44f77a2dc391c203bbee1a7d695a53ba982bfed03a7370a7af8c669"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aosguard-darwin-arm64"
      sha256 "da32c2e9fdeacd97fbb31a13312ffde267835d2fd95c4f05e2d0f40e10d58d66"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1dd5d2d2555259b6febe69617ba1507a16b34f695f3109c42c06eb6b30378db4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aos-linux-amd64"
      sha256 "14049612235c3aa9f79dc52729984fe72123993b60c071ab308780f90cde65bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aoscompose-linux-amd64"
        sha256 "14049612235c3aa9f79dc52729984fe72123993b60c071ab308780f90cde65bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aosguard-linux-amd64"
        sha256 "cadaa2a6ba2b037fc4e4079b821b3a488f8a3052af85573dcde9154d80d2332d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/treehouse-linux-amd64"
        sha256 "db87b444448225bf12f5b84084125a88997ee7cbe04b2d7455054b16945281c1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aos-linux-arm64"
      sha256 "57f4921791e2738654e6b4be95b4a69089264c087f81746b7cbedb29d81d5ea6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aoscompose-linux-arm64"
        sha256 "57f4921791e2738654e6b4be95b4a69089264c087f81746b7cbedb29d81d5ea6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/aosguard-linux-arm64"
        sha256 "5a4ea253542c3709302669d2281bc2415d10462e79c88f6daf8055dd3bfc3b4c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1164.0/treehouse-linux-arm64"
        sha256 "272f9ddbc6e98d1b8a4caa84ea34b0c20d7bd2bb47651fc3ae3d53ac9b090c22"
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
