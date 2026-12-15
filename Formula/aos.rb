class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.933.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aos-darwin-arm64"
    sha256 "f4eed94b48b1fa71f1ffb8ae0c6f2834fd369a366eb8987d93fe1f11ef7aa698"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aoscompose-darwin-arm64"
      sha256 "f4eed94b48b1fa71f1ffb8ae0c6f2834fd369a366eb8987d93fe1f11ef7aa698"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aosguard-darwin-arm64"
      sha256 "9506a286c599976be468c291ec60cbd34dffe96d4f3beb32281ae620c8b3e039"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4f69a30c30c349a61e69ec895f8c7ae7f2356f30a6680791601d1fb6d7d95d59"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aos-linux-amd64"
      sha256 "a22e48b342a8980f8d1a18ac4c46da217d8b9931798486857e9decec0cb29727"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aoscompose-linux-amd64"
        sha256 "a22e48b342a8980f8d1a18ac4c46da217d8b9931798486857e9decec0cb29727"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aosguard-linux-amd64"
        sha256 "9d5e928aee2c12e2f7961654a3b492c018fb5e2668b43a6fd21dbca8344af2ea"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/treehouse-linux-amd64"
        sha256 "887f36109bfa7ee72e8d0840950c2cadf38de0af20d80acbda510830350c7e98"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aos-linux-arm64"
      sha256 "734cf8696539941d1b732245a7d8ce78de8bc33860dd59a7b1afedf5fc5e7728"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aoscompose-linux-arm64"
        sha256 "734cf8696539941d1b732245a7d8ce78de8bc33860dd59a7b1afedf5fc5e7728"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/aosguard-linux-arm64"
        sha256 "cdbb0251e57ec53f0cab7f6cf6ce57a6c895234dfc41699c8539626b4fb870c3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.933.0/treehouse-linux-arm64"
        sha256 "5c5c12e507ddddd800479af00c8271dd52d6638b07119d757c82c84ccdb3ef9f"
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
