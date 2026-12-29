class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1156.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aos-darwin-arm64"
    sha256 "c6f8115e1362fc9ab4eecbe582c8bfe0a6aac431d5eb260e4f0cb84ac9238718"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aoscompose-darwin-arm64"
      sha256 "c6f8115e1362fc9ab4eecbe582c8bfe0a6aac431d5eb260e4f0cb84ac9238718"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aosguard-darwin-arm64"
      sha256 "7e6ceb7aace729e2f2c1cd1073b2d7f4fec91156579d5b504f45592014501f36"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "68c113cab98f79f098ef1c7b7872f82e7430380b8cf827b8f60c0a656f90cb77"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aos-linux-amd64"
      sha256 "29bcd3d549d962d310b0c04d9147fdfa10b24301e84766bf46678a07abd6b2de"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aoscompose-linux-amd64"
        sha256 "29bcd3d549d962d310b0c04d9147fdfa10b24301e84766bf46678a07abd6b2de"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aosguard-linux-amd64"
        sha256 "9c446b381d7e2015a9e804a3f8b9a5d89c6e97136cdcb0acc568614da6cac0ce"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/treehouse-linux-amd64"
        sha256 "fed5879824a4734bfd58f6844386f37bfbecaae361c1e218d3ee7e798ec8fd0a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aos-linux-arm64"
      sha256 "31483d6bda94e32db9622f3e7efe728c16b24e2b4224eb95369c0f0921ca17be"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aoscompose-linux-arm64"
        sha256 "31483d6bda94e32db9622f3e7efe728c16b24e2b4224eb95369c0f0921ca17be"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/aosguard-linux-arm64"
        sha256 "f99df0a9ce5db5aa4ffc04a987ca03ec777697b448fe58544d04610519d4aa1e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1156.0/treehouse-linux-arm64"
        sha256 "6095fdcdf6d89081f635f7ed08ff0dc08804e89ba400cf946e0aa58567bc2b3c"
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
