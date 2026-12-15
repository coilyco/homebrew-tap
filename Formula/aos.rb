class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.927.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aos-darwin-arm64"
    sha256 "e4d9701958f2f68c53552ed72d19d1b94a92d8be2d068a251842f9448f348978"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aoscompose-darwin-arm64"
      sha256 "e4d9701958f2f68c53552ed72d19d1b94a92d8be2d068a251842f9448f348978"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aosguard-darwin-arm64"
      sha256 "4790eb89daeee9dd4db58c3e452aa1abd0ea48f3ff40014dac89c5a26eb2eb0f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0cae7a03d84528b945ad65590a7188864b694403f042dd11aeff74b363607bd5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aos-linux-amd64"
      sha256 "c2c82f5fc4860e3fb7dd636bccf47a1919bc52f61b8ec8fc136a0abd24d4ada0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aoscompose-linux-amd64"
        sha256 "c2c82f5fc4860e3fb7dd636bccf47a1919bc52f61b8ec8fc136a0abd24d4ada0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aosguard-linux-amd64"
        sha256 "f02045ff8b3f7525acc027f69adecc603f2a368cfcf4e84ad093b231b796fba6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/treehouse-linux-amd64"
        sha256 "3fbc94c9c7ec52bf7100587dc1d38be90ded9ba40bab3409b590cfdea6b0bb3b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aos-linux-arm64"
      sha256 "8036426646cfe1ef94397676b5237a4808628c39385dd15e5bdb02588761f8d1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aoscompose-linux-arm64"
        sha256 "8036426646cfe1ef94397676b5237a4808628c39385dd15e5bdb02588761f8d1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/aosguard-linux-arm64"
        sha256 "f487cb3233b87ea3da4bcec1159ebea6b04a309bfc4f26b31a6f5821e209483f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.927.0/treehouse-linux-arm64"
        sha256 "2ba3f0389d845b3b59e62b735d3b37eff763e895da1d2080b85146dc3c6ed305"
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
