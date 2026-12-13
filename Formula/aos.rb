class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.837.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aos-darwin-arm64"
    sha256 "ac756989f0975e5500381970195053eeff528333e3efcb56420f87ead9431ed9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aoscompose-darwin-arm64"
      sha256 "ac756989f0975e5500381970195053eeff528333e3efcb56420f87ead9431ed9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aosguard-darwin-arm64"
      sha256 "0eff94e2efb1997eb68db0c26ebe21a1f7694f60197952c76a00b50730d38d73"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3d6e13b7a18430c421316217f8bac101eefffd03bd60c9f0acd9e4fae27f09c3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aos-linux-amd64"
      sha256 "74c5b419570e24b72f8c33946731dfea1e21eb58e814568b6ee8ab60b78c025a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aoscompose-linux-amd64"
        sha256 "74c5b419570e24b72f8c33946731dfea1e21eb58e814568b6ee8ab60b78c025a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aosguard-linux-amd64"
        sha256 "2fc161993b4ddd76790708d7ecdbb57a79c90e6f063c9b5e22e393b67ce172c0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/treehouse-linux-amd64"
        sha256 "eb2381b64cdcdf78eb10d01911a1235ea13e94889f161f656e4d41b728e84a12"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aos-linux-arm64"
      sha256 "408631c5d4a354d0305068a6134af325c3dfa50aae6afcf4c8b416745a8128ab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aoscompose-linux-arm64"
        sha256 "408631c5d4a354d0305068a6134af325c3dfa50aae6afcf4c8b416745a8128ab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/aosguard-linux-arm64"
        sha256 "6ee14a496e37867670abd407057c4e981560466f6de1bf95b653abdf8f65f648"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.837.0/treehouse-linux-arm64"
        sha256 "a2c8c9378639cc04f5318f4c9cde8d152c6da857d97b4f340c8c578bb4f08539"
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
