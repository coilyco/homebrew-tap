class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.826.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aos-darwin-arm64"
    sha256 "632b5cd7a40a832f091fe0190dde1c177528ded32587e4fee699fa90943a24a9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aoscompose-darwin-arm64"
      sha256 "632b5cd7a40a832f091fe0190dde1c177528ded32587e4fee699fa90943a24a9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aosguard-darwin-arm64"
      sha256 "38f78e39549dfc23627ff7dc5c1b154e78336bc4a7b2072e4d2feed81fd98ac7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d01f12ba61226fdeef7676a164f20a2ac9d130bf4cbed75548b13e0c1dbc28da"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aos-linux-amd64"
      sha256 "663221e099095704a93b09e2f8445f743b476790346676aafff6649dc81ced49"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aoscompose-linux-amd64"
        sha256 "663221e099095704a93b09e2f8445f743b476790346676aafff6649dc81ced49"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aosguard-linux-amd64"
        sha256 "2c4c3a85a46fb3b7ae15edccc877eb5c32e7da1d0e80ab9dd4a0a9daf81be95e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/treehouse-linux-amd64"
        sha256 "e0cb4c55645c2137b010ca109015f6aad6107036ef9ca48d0e8f77c6519efce9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aos-linux-arm64"
      sha256 "f41237277633471a988672d779cf4dca64547109de5920e9255ea94f92552c24"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aoscompose-linux-arm64"
        sha256 "f41237277633471a988672d779cf4dca64547109de5920e9255ea94f92552c24"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/aosguard-linux-arm64"
        sha256 "00ad35be2027685af0c50d0332fec92b401256ea8eb0f039da66020cdfe9c2db"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.826.0/treehouse-linux-arm64"
        sha256 "5e0c34890a081876108c256841998f30580fce7f2a4a20f7e7b0e254ba6cfa2b"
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
