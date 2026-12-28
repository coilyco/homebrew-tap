class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1141.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aos-darwin-arm64"
    sha256 "11e851050f370c32577bab563cf582ccef84ea0861fb6bef36a4a3bce926849e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aoscompose-darwin-arm64"
      sha256 "11e851050f370c32577bab563cf582ccef84ea0861fb6bef36a4a3bce926849e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aosguard-darwin-arm64"
      sha256 "0990ec3aaf92f1a57f6a7ea830fc02aef4d6744cd16b5ee6235f8b9339637d2c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2b62a6e0293e3b02a3f032b5d56f105eef042369f2117e03e8766d465d881978"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aos-linux-amd64"
      sha256 "5e86a6caba5d952d6eeef880728d299e85bd70bd171067f2343ed940870b9782"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aoscompose-linux-amd64"
        sha256 "5e86a6caba5d952d6eeef880728d299e85bd70bd171067f2343ed940870b9782"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aosguard-linux-amd64"
        sha256 "fc7d41eb2899c18b45bd8a6fd60710a83c562f8828fdb0711742273a1e9fe2d6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/treehouse-linux-amd64"
        sha256 "62015eed145fc58e97e6ce849c18acba42e3e1617a7788b65784a09ff08ff3cd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aos-linux-arm64"
      sha256 "3401c53b658aafcf5c3676e23e8e09966560ca9195f46cde3973f3838dd4c9d2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aoscompose-linux-arm64"
        sha256 "3401c53b658aafcf5c3676e23e8e09966560ca9195f46cde3973f3838dd4c9d2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/aosguard-linux-arm64"
        sha256 "a88a9a995766bfaf2f7b3c5b41b3487744d8ea066e2bc4bb4f61f8afdeb763a5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1141.0/treehouse-linux-arm64"
        sha256 "b1d6133f8d956b2e6222bdcaea122609070f61534376b6d4bf5c4005c72bced4"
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
