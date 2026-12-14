class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.858.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aos-darwin-arm64"
    sha256 "1803dbdf43b90a831503bfdc359722135fb057c95cc62128f3623929a27cee96"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aoscompose-darwin-arm64"
      sha256 "1803dbdf43b90a831503bfdc359722135fb057c95cc62128f3623929a27cee96"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aosguard-darwin-arm64"
      sha256 "7313e530f549fa0aabf2f786aeb7b2c38cce1daa6e5c3a5c49da3b28e8054331"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4e77d9603e42fe9fcb1f06b002a5c46eac012737931444128dec840282de7fdf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aos-linux-amd64"
      sha256 "d77b9f4c4123fcbfd55db85d99dd8865c60aaa3125270669bb50a3b87ff6d42d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aoscompose-linux-amd64"
        sha256 "d77b9f4c4123fcbfd55db85d99dd8865c60aaa3125270669bb50a3b87ff6d42d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aosguard-linux-amd64"
        sha256 "13fe40c0952fb170ae184637bea450d12f202463cbcb4fbb61e153986f59a8b4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/treehouse-linux-amd64"
        sha256 "cbe6bac8360d7b5ff0ed32a689690cde1fbc0e1bd34f101e28f150ab729b4299"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aos-linux-arm64"
      sha256 "4afce843fe6c5cf156f6a9ee756ed046559c8f2932b21fa88df7e3e332f2c8de"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aoscompose-linux-arm64"
        sha256 "4afce843fe6c5cf156f6a9ee756ed046559c8f2932b21fa88df7e3e332f2c8de"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/aosguard-linux-arm64"
        sha256 "67e98c666eaa1d29fc1b4428c571e5a5fb98f7240f9abbc7f91fe3d61fce61bc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.858.0/treehouse-linux-arm64"
        sha256 "4a06243f41e53520129c37a529264aa11da0f57d8dc3d0254e13bc9eea42d27a"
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
