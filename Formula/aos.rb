class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1191.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aos-darwin-arm64"
    sha256 "be664dcf25423f5b9ee80c1f2c62cb5a8fa155988444e569d4464d90183df397"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aoscompose-darwin-arm64"
      sha256 "be664dcf25423f5b9ee80c1f2c62cb5a8fa155988444e569d4464d90183df397"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aosguard-darwin-arm64"
      sha256 "ba39638fd6380c77861134006f103752ec777d25305465d950120c0b39ec1d11"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3d00e0b82b08d28fc2da6890ae6e909ad9f2a9d9136a37fe267f28d7476870df"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aos-linux-amd64"
      sha256 "d3ef1ae2fb0fa72306816945e0100989f6571c690bf679ca2500c1234628757e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aoscompose-linux-amd64"
        sha256 "d3ef1ae2fb0fa72306816945e0100989f6571c690bf679ca2500c1234628757e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aosguard-linux-amd64"
        sha256 "b3d284d6c7ff4dc76065338ff9ea804229d7effd9576764b8d92836c3742e793"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/treehouse-linux-amd64"
        sha256 "f9814e65aa7d3b6a173afed98e03d6b20704a19ffb329be272569e2b2be09cb2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aos-linux-arm64"
      sha256 "75594a1ef1430c70ce775807815cde5dadd89b9a6e91249bbb52b4c0b88547ff"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aoscompose-linux-arm64"
        sha256 "75594a1ef1430c70ce775807815cde5dadd89b9a6e91249bbb52b4c0b88547ff"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/aosguard-linux-arm64"
        sha256 "971ceffd416a203f6c729354e32f89150b1dd7ba9ce73b283a17f23fcaef4fdb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1191.0/treehouse-linux-arm64"
        sha256 "d6365f28a7fecb7a1d07854f9a52bc04a5583430bbcd87cbe531add2ac2f8303"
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
