class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.779.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aos-darwin-arm64"
    sha256 "7ecc457b145856de68fb103358223aa43bab858ef97a7729ecc5ea67fac85670"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aoscompose-darwin-arm64"
      sha256 "7ecc457b145856de68fb103358223aa43bab858ef97a7729ecc5ea67fac85670"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aosguard-darwin-arm64"
      sha256 "e6137cfc9d63ffe946c9b577f516c889584e64c720dc795c797a5ae8216634f5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f8e510fafa128f9d66d0a2a8cba4d108defbf25c8742737355b159cd495a957c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aos-linux-amd64"
      sha256 "055df793ced40272a54eb184596a537a06a7f4db0e6c03563a24712f9bf79fba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aoscompose-linux-amd64"
        sha256 "055df793ced40272a54eb184596a537a06a7f4db0e6c03563a24712f9bf79fba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aosguard-linux-amd64"
        sha256 "6babef55392e73c49d73772aa1b599c42343b993a8b17cd67e39ed4339b79e5e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/treehouse-linux-amd64"
        sha256 "6255b341c578d1e746601fabfd1c40b818ce82ffc00ed9339f98b07c5a509ff7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aos-linux-arm64"
      sha256 "e70fa5f21e7d42bd21f8663f4a9788d1ac8c529a71b336523cd5bbe66b1f57ee"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aoscompose-linux-arm64"
        sha256 "e70fa5f21e7d42bd21f8663f4a9788d1ac8c529a71b336523cd5bbe66b1f57ee"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/aosguard-linux-arm64"
        sha256 "c0e562c812e64352ffb4cb167bf9bb4bdded365628f767f32adbcb9b26059931"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.779.0/treehouse-linux-arm64"
        sha256 "4e68a3d1bc35c94132b5bd87b4473241539f6dac786ba8ed5075103d1ae5a856"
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
