class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.753.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aos-darwin-arm64"
    sha256 "97998785d9d456e2005ef980dfcea9ac409dc66da26fb3f9289816b8b1adf77d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aoscompose-darwin-arm64"
      sha256 "97998785d9d456e2005ef980dfcea9ac409dc66da26fb3f9289816b8b1adf77d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aosguard-darwin-arm64"
      sha256 "f3616b9d83eaf025874240b5065ea8f88fc363351d253300518ab4f0b50bd135"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a01110dc6c359c960efe6b3ee86fa353aa8d2f7833819711a72577cc2d518e9b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aos-linux-amd64"
      sha256 "4c8c201b4312a32641ba9728d35dbe5ac0bf98d465cc93e657a896d68dff7461"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aoscompose-linux-amd64"
        sha256 "4c8c201b4312a32641ba9728d35dbe5ac0bf98d465cc93e657a896d68dff7461"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aosguard-linux-amd64"
        sha256 "02f0e054b2ecd318708258ced2c1fa30a95f6b1cd482a3a8dc3c9ef55dd19947"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/treehouse-linux-amd64"
        sha256 "57b0258ac314190132d97f25f923bd9bbbac108b58daf8625efac757b81be5e8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aos-linux-arm64"
      sha256 "0e518ecb4d3d19d58949545f2e9d9156d0e889fb74a9b9ce7ee4f941003c9c93"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aoscompose-linux-arm64"
        sha256 "0e518ecb4d3d19d58949545f2e9d9156d0e889fb74a9b9ce7ee4f941003c9c93"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/aosguard-linux-arm64"
        sha256 "a48baa7d90be339e9ed4aab533c7b70a11a3a90142a08cb7391a5317646a1735"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.753.0/treehouse-linux-arm64"
        sha256 "bc37ef6a21b374583a67b72ae9818c1430b6ec4109a6f4a9d9c0019243aa4798"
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
