class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.912.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aos-darwin-arm64"
    sha256 "1f5ae129c1db6de9ce6d8dc41f9683c353a30565a39e9da0f3fb18b52497210d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aoscompose-darwin-arm64"
      sha256 "1f5ae129c1db6de9ce6d8dc41f9683c353a30565a39e9da0f3fb18b52497210d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aosguard-darwin-arm64"
      sha256 "88814468b97bd338417166fd8bbaf9426f4669ed8719e785d6ff0a6410ea303a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "eaf9314fb98bdd4c8502094759d1e893399b951a051c745f1e77596f70172274"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aos-linux-amd64"
      sha256 "a023907219fb2290558991e8d217d02324c5798cdd3223cda38a7be090dae7be"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aoscompose-linux-amd64"
        sha256 "a023907219fb2290558991e8d217d02324c5798cdd3223cda38a7be090dae7be"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aosguard-linux-amd64"
        sha256 "b4c7ec6da40c4aa897590c77a18216f3c8c6f068e2c9d9fde3265ecd80fe4a24"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/treehouse-linux-amd64"
        sha256 "de9d69b4b19e20cfea4fcb07fba2b1521249071713b70c44bc3eea4abf7e632c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aos-linux-arm64"
      sha256 "dd4cb875dd95da54773e3258c37a2e4e3bbb731189a43949aa2fcc840575b502"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aoscompose-linux-arm64"
        sha256 "dd4cb875dd95da54773e3258c37a2e4e3bbb731189a43949aa2fcc840575b502"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/aosguard-linux-arm64"
        sha256 "8c599a33709a0c58fb6df441ab5b550320ec8e3f34ef9f3c1d05683bc783f706"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.912.0/treehouse-linux-arm64"
        sha256 "e950788d5f562337bc2254693ef90b3c24a5ce80107ef1f85edecab5f2c082ea"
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
