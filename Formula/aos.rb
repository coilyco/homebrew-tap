class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1157.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aos-darwin-arm64"
    sha256 "79b8777cd5b8d6638c72f81dd5d167cba7c0a0378bb8d01fea3b704a6461419a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aoscompose-darwin-arm64"
      sha256 "79b8777cd5b8d6638c72f81dd5d167cba7c0a0378bb8d01fea3b704a6461419a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aosguard-darwin-arm64"
      sha256 "971b754a3707990c336a73c379603af80412c79bf390e6563a004cf255392e44"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ca463899640aad10b1fed0d909f2616dcb24115b323c2edcb29f174478c06c07"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aos-linux-amd64"
      sha256 "8f06fdfaae308f41fd093bd17eebc712774909dd0af20196bb7a56f362634c9b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aoscompose-linux-amd64"
        sha256 "8f06fdfaae308f41fd093bd17eebc712774909dd0af20196bb7a56f362634c9b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aosguard-linux-amd64"
        sha256 "0ca715f6000f9b6fa2ca70c00572eea2d51fe601d164cc24ade6c8ecb4cec938"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/treehouse-linux-amd64"
        sha256 "5f4371930a4161d7049d777d01690a28f7adc41765342fe49a313367c3a490c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aos-linux-arm64"
      sha256 "81e607b3f449bd7f564eec10c1c70c41a8c39bf3bae1370d6b86d7cd4e5fe975"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aoscompose-linux-arm64"
        sha256 "81e607b3f449bd7f564eec10c1c70c41a8c39bf3bae1370d6b86d7cd4e5fe975"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/aosguard-linux-arm64"
        sha256 "addb7f08688d197600c63ef67d27e160eca12af555e446b441f10f6a7b5e42a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1157.0/treehouse-linux-arm64"
        sha256 "7e8d8a7503ccb1278b2bfefe270d46d44c86b715acf872e36a7b0985622d69fe"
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
