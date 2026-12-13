class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.843.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aos-darwin-arm64"
    sha256 "d5f5e240a47f4dcfea5cc3f3f894b03e8aec80f81f3ed200507e0b42ad6a2827"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aoscompose-darwin-arm64"
      sha256 "d5f5e240a47f4dcfea5cc3f3f894b03e8aec80f81f3ed200507e0b42ad6a2827"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aosguard-darwin-arm64"
      sha256 "3a5e01279e08b31ad51e9b11b9736e13605603b52c260e438bb78767ad798ee7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "571c6f941a68c07a54451d49f0877515723a5a69a6dcd17fcc8f57e0e0519de3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aos-linux-amd64"
      sha256 "f90133c4a48b0e122b234776ed522c3152e98f7ffff3bde626606f64649513d0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aoscompose-linux-amd64"
        sha256 "f90133c4a48b0e122b234776ed522c3152e98f7ffff3bde626606f64649513d0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aosguard-linux-amd64"
        sha256 "4788db30e478febb962a7fb624c88b3227c14a2fb3cb00c8de0c8e2fc633f291"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/treehouse-linux-amd64"
        sha256 "4c66ab10eb9842f546f1d53f4f511fa71b28d41a9dbba87ef4d1b03e2e02a7f6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aos-linux-arm64"
      sha256 "4c5f8f0c7f58baceffb1d699be08bc034447158ac7a86d07c91b911448648d74"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aoscompose-linux-arm64"
        sha256 "4c5f8f0c7f58baceffb1d699be08bc034447158ac7a86d07c91b911448648d74"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/aosguard-linux-arm64"
        sha256 "8a40129a69c74c27865d47a1617292ccde65b95b99a743ff9200495aa88a4559"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.843.0/treehouse-linux-arm64"
        sha256 "994c2bbc701378b98d9b4a77572476855a068ec0e096a4a33795e40e247d54be"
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
