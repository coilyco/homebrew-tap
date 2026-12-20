class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.994.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aos-darwin-arm64"
    sha256 "332541d18acdead04c097894dca13338785621c2c51423ec1938bcdd04f674a1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aoscompose-darwin-arm64"
      sha256 "332541d18acdead04c097894dca13338785621c2c51423ec1938bcdd04f674a1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aosguard-darwin-arm64"
      sha256 "772e2dc8d9a58292ea01a8d4e8c7ba1d40707eb606743427c838b609ef60e2cb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ce7ad0d7b2b4a2f4144213bb6818813586d61e661263800647620283ce76af9c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aos-linux-amd64"
      sha256 "7e1cec2331bfccf6396c3adbc29cf320c3eba20a70caca79c08b6cb559776c55"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aoscompose-linux-amd64"
        sha256 "7e1cec2331bfccf6396c3adbc29cf320c3eba20a70caca79c08b6cb559776c55"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aosguard-linux-amd64"
        sha256 "cafcd6e4bf15117d7f977a09cdbf1206222e2ae51fed53ec5ab189ec4271a2b7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/treehouse-linux-amd64"
        sha256 "5f0c03e045262a674cde78eafb65de7d70a4983c4afc31ed752e1c7db3c7ec2d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aos-linux-arm64"
      sha256 "dc733f5c287c86bced6e403040e01c78a05b0604fae35e86204398012d94bf23"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aoscompose-linux-arm64"
        sha256 "dc733f5c287c86bced6e403040e01c78a05b0604fae35e86204398012d94bf23"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/aosguard-linux-arm64"
        sha256 "a014cc910cd36d2b9541360d7105946eaf4f65e5a0d312e21eae4cc307d2c06b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.994.0/treehouse-linux-arm64"
        sha256 "6f79b991334cc946f1032449f037984e8e817a9e3fc6ab9ec306ee5756321ea0"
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
